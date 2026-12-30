import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/api_config.dart';
import '../../core/utils/api_error_mapper.dart';
import '../models/attendance_models.dart';
import '../models/task_models.dart';

class ApiException implements Exception {
  final String code;
  final String message;
  final int statusCode;
  final Map<String, dynamic>? data;

  const ApiException({
    required this.code,
    required this.message,
    required this.statusCode,
    this.data,
  });

  bool get isUnauthorized => statusCode == 401 || code == 'UNAUTHORIZED';
  bool get shouldForceLogout =>
      isUnauthorized || code == 'ROLE_NOT_DEVELOPER';

  @override
  String toString() => message;
}

class AbizarApiService {
  /// Single-flight lock so concurrent requests on cold start / resume
  /// share one refreshSession() call instead of triggering parallel rotations.
  static Future<Session?>? _refreshLock;

  final void Function()? onUnauthorized;

  AbizarApiService({this.onUnauthorized});

  /// Returns a guaranteed active access token.
  /// If expired or within 60s of expiry (or [forceRefresh] is true),
  /// awaits a single-flight Supabase refreshSession() before returning.
  ///
  /// Throws [ApiException] with `NETWORK_ERROR` / `TIMEOUT` when offline so
  /// callers NEVER log the user out due to connectivity issues.
  Future<String?> getValidAccessToken({bool forceRefresh = false}) async {
    final auth = Supabase.instance.client.auth;
    final session = auth.currentSession;
    if (session == null) return null;

    final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final exp = session.expiresAt ?? 0;
    final needsRefresh = forceRefresh || (exp > 0 && (exp - nowSec) <= 60);

    if (!needsRefresh) return session.accessToken;

    _refreshLock ??= auth
        .refreshSession()
        .then((res) => res.session)
        .whenComplete(() => _refreshLock = null);

    try {
      final fresh = await _refreshLock!.timeout(const Duration(seconds: 20));
      return fresh?.accessToken ?? auth.currentSession?.accessToken;
    } on SocketException {
      throw const ApiException(
        code: 'NETWORK_ERROR',
        message: 'Tidak ada koneksi internet. Periksa jaringan Anda.',
        statusCode: 0,
      );
    } on http.ClientException {
      throw const ApiException(
        code: 'NETWORK_ERROR',
        message: 'Tidak ada koneksi internet. Periksa jaringan Anda.',
        statusCode: 0,
      );
    } on TimeoutException {
      throw const ApiException(
        code: 'TIMEOUT',
        message: 'Koneksi ke server terlalu lama. Silakan coba lagi.',
        statusCode: 408,
      );
    } on AuthRetryableFetchException {
      throw const ApiException(
        code: 'NETWORK_ERROR',
        message: 'Tidak dapat menyegarkan sesi. Periksa koneksi internet Anda.',
        statusCode: 0,
      );
    } on AuthException {
      // Refresh token truly invalid/revoked -> caller will perform local sign-out
      return null;
    } catch (_) {
      throw const ApiException(
        code: 'NETWORK_ERROR',
        message: 'Gagal menyegarkan sesi. Periksa koneksi internet Anda.',
        statusCode: 0,
      );
    }
  }

  Map<String, String> _buildHeaders(String token) => {
        'Content-Type': 'application/json',
        'apikey': AbizarApiConfig.supabaseAnonKey,
        'Authorization': 'Bearer $token',
      };

  Future<void> _forceLocalSignOut() async {
    try {
      await Supabase.instance.client.auth.signOut(scope: SignOutScope.local);
    } catch (_) {}
    onUnauthorized?.call();
  }

  /// Centralized wrapper for ALL attendance-api requests:
  /// 1. Ensures valid access token (single-flight refresh if <= 60s left).
  /// 2. On HTTP 401, forces refresh once and retries the request 1x.
  /// 3. Only signs out locally if refresh fails or retry still returns 401.
  /// 4. Never signs out on network/timeout errors.
  Future<Map<String, dynamic>> _sendAuthorized(
    Future<http.Response> Function(Map<String, String> headers) requestFn,
  ) async {
    try {
      final token = await getValidAccessToken();
      if (token == null || token.isEmpty) {
        await _forceLocalSignOut();
        throw ApiException(
          code: 'UNAUTHORIZED',
          message: ApiErrorMapper.mapMessage(code: 'UNAUTHORIZED'),
          statusCode: 401,
        );
      }

      var res = await requestFn(_buildHeaders(token))
          .timeout(const Duration(seconds: 25));

      // First HTTP 401: do NOT logout yet — force refresh & retry 1x
      if (res.statusCode == 401) {
        final freshToken = await getValidAccessToken(forceRefresh: true);
        if (freshToken != null && freshToken.isNotEmpty) {
          res = await requestFn(_buildHeaders(freshToken))
              .timeout(const Duration(seconds: 25));
        }
      }

      // Still 401 after retry -> session is genuinely expired, perform local logout
      if (res.statusCode == 401) {
        await _forceLocalSignOut();
        throw ApiException(
          code: 'UNAUTHORIZED',
          message: ApiErrorMapper.mapMessage(code: 'UNAUTHORIZED'),
          statusCode: 401,
        );
      }

      return await _parseAndValidateResponse(res);
    } on ApiException {
      rethrow;
    } on SocketException {
      throw const ApiException(
        code: 'NETWORK_ERROR',
        message: 'Tidak ada koneksi internet. Periksa jaringan Anda.',
        statusCode: 0,
      );
    } on http.ClientException {
      throw const ApiException(
        code: 'NETWORK_ERROR',
        message: 'Tidak ada koneksi internet. Periksa jaringan Anda.',
        statusCode: 0,
      );
    } on TimeoutException {
      throw const ApiException(
        code: 'TIMEOUT',
        message: 'Koneksi ke server terlalu lama. Silakan coba lagi.',
        statusCode: 408,
      );
    } catch (_) {
      throw const ApiException(
        code: 'UNEXPECTED_ERROR',
        message: 'Terjadi gangguan saat menghubungi server. Silakan coba lagi.',
        statusCode: 0,
      );
    }
  }

  Future<Map<String, dynamic>> _parseAndValidateResponse(
    http.Response res,
  ) async {
    Map<String, dynamic> decoded;
    try {
      decoded = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException(
        code: 'INVALID_RESPONSE',
        message: 'Respons server tidak valid (HTTP ${res.statusCode}).',
        statusCode: res.statusCode,
      );
    }

    final ok = decoded['ok'] == true;
    final code = (decoded['code'] ?? 'UNKNOWN_ERROR').toString();
    final serverMessage = decoded['message']?.toString();
    final data = decoded['data'] is Map<String, dynamic>
        ? decoded['data'] as Map<String, dynamic>
        : null;

    if (code == 'UNAUTHORIZED') {
      await _forceLocalSignOut();
      throw ApiException(
        code: 'UNAUTHORIZED',
        message: ApiErrorMapper.mapMessage(
          code: 'UNAUTHORIZED',
          serverMessage: serverMessage,
          data: data,
        ),
        statusCode: 401,
        data: data,
      );
    }

    if (!ok || res.statusCode >= 400) {
      throw ApiException(
        code: code,
        message: ApiErrorMapper.mapMessage(
          code: code,
          serverMessage: serverMessage,
          data: data,
        ),
        statusCode: res.statusCode,
        data: data,
      );
    }

    return decoded;
  }

  /// 1. Beranda & Profile (6-box Rekap Presensi + setting WFO/WFH + status hari ini)
  Future<AppConfigData> getConfig() async {
    final json = await _sendAuthorized(
      (headers) => http.get(
        Uri.parse('${AbizarApiConfig.apiBaseUrl}/config'),
        headers: headers,
      ),
    );
    return AppConfigData.fromJson(
      (json['data'] as Map<String, dynamic>?) ?? const {},
    );
  }

  /// 2. Tab Kehadiran (Kalender bulanan + Daftar Hadir per tanggal)
  Future<CalendarData> getCalendar({required String month}) async {
    final uri = Uri.parse('${AbizarApiConfig.apiBaseUrl}/calendar').replace(
      queryParameters: {'month': month},
    );
    final json = await _sendAuthorized(
      (headers) => http.get(uri, headers: headers),
    );
    return CalendarData.fromJson(
      (json['data'] as Map<String, dynamic>?) ?? const {},
    );
  }

  /// 3. Scan QR - Presensi
  Future<ScanResultData> submitScan({
    required String qrPayload,
    required String workMode,
    String intent = 'AUTO',
    double? lat,
    double? lng,
    String? deviceId,
    String? deviceName,
    String? notes,
  }) async {
    final json = await _sendAuthorized(
      (headers) => http.post(
        Uri.parse('${AbizarApiConfig.apiBaseUrl}/scan'),
        headers: headers,
        body: jsonEncode({
          'qrPayload': qrPayload,
          'workMode': workMode,
          'intent': intent,
          'lat': ?lat,
          'lng': ?lng,
          'deviceId': ?deviceId,
          'deviceName': ?deviceName,
          if (notes != null && notes.isNotEmpty) 'notes': notes,
        }),
      ),
    );

    final data = (json['data'] as Map<String, dynamic>?) ?? const {};
    return ScanResultData(
      code: (json['code'] ?? 'CHECK_IN_SUCCESS').toString(),
      message: (json['message'] ?? 'Presensi berhasil dicatat.').toString(),
      type: (data['type'] ?? 'CHECK_IN').toString(),
      log: data['log'] is Map<String, dynamic>
          ? AttendanceLogModel.fromJson(data['log'] as Map<String, dynamic>)
          : null,
    );
  }

  /// 4. Absen WFH Langsung (tanpa QR jika diizinkan Admin)
  Future<ScanResultData> submitWfh({
    String intent = 'AUTO',
    double? lat,
    double? lng,
    String? deviceId,
    String? deviceName,
    String? notes,
  }) async {
    final json = await _sendAuthorized(
      (headers) => http.post(
        Uri.parse('${AbizarApiConfig.apiBaseUrl}/wfh'),
        headers: headers,
        body: jsonEncode({
          'intent': intent,
          'lat': ?lat,
          'lng': ?lng,
          'deviceId': ?deviceId,
          'deviceName': ?deviceName,
          if (notes != null && notes.isNotEmpty) 'notes': notes,
        }),
      ),
    );

    final data = (json['data'] as Map<String, dynamic>?) ?? const {};
    return ScanResultData(
      code: (json['code'] ?? 'CHECK_IN_SUCCESS').toString(),
      message: (json['message'] ?? 'Presensi WFH berhasil dicatat.').toString(),
      type: (data['type'] ?? 'CHECK_IN').toString(),
      log: data['log'] is Map<String, dynamic>
          ? AttendanceLogModel.fromJson(data['log'] as Map<String, dynamic>)
          : null,
    );
  }

  /// 5. Tab Penugasan — Ambil Kanban TODO | DOING | DONE
  Future<TasksBoardData> getTasks({String? projectId}) async {
    final uri = Uri.parse('${AbizarApiConfig.apiBaseUrl}/tasks').replace(
      queryParameters: projectId != null && projectId.isNotEmpty
          ? {'projectId': projectId}
          : null,
    );
    final json = await _sendAuthorized(
      (headers) => http.get(uri, headers: headers),
    );
    return TasksBoardData.fromJson(
      (json['data'] as Map<String, dynamic>?) ?? const {},
    );
  }

  /// 6. Tab Penugasan — "+ Tambah tugas"
  Future<void> createTask({
    String? projectId,
    required String judul,
    String catatan = '',
    String column = 'todo',
    String priority = 'Medium',
    String tag = 'Fitur',
    String? dueDate,
  }) async {
    await _sendAuthorized(
      (headers) => http.post(
        Uri.parse('${AbizarApiConfig.apiBaseUrl}/tasks'),
        headers: headers,
        body: jsonEncode({
          if (projectId != null && projectId.isNotEmpty) 'projectId': projectId,
          'judul': judul,
          'catatan': catatan,
          'column': column,
          'priority': priority,
          'tag': tag,
          if (dueDate != null && dueDate.isNotEmpty) 'dueDate': dueDate,
        }),
      ),
    );
  }

  /// 7. Tab Penugasan — Pindah Kolom / Edit Tugas / Update Checklist
  Future<void> updateTask({
    required String cardId,
    String? column,
    String? judul,
    String? catatan,
    String? priority,
    String? dueDate,
    List<Map<String, dynamic>>? checklist,
  }) async {
    await _sendAuthorized(
      (headers) => http.patch(
        Uri.parse('${AbizarApiConfig.apiBaseUrl}/tasks'),
        headers: headers,
        body: jsonEncode({
          'cardId': cardId,
          'column': ?column,
          'judul': ?judul,
          'catatan': ?catatan,
          'priority': ?priority,
          'dueDate': ?dueDate,
          'checklist': ?checklist,
        }),
      ),
    );
  }

  /// 8. Ikon Lonceng — Daftar Notifikasi Developer
  Future<List<NotificationItemModel>> getNotifications() async {
    final json = await _sendAuthorized(
      (headers) => http.get(
        Uri.parse('${AbizarApiConfig.apiBaseUrl}/notifications'),
        headers: headers,
      ),
    );
    final data = (json['data'] as Map<String, dynamic>?) ?? const {};
    final items = (data['items'] as List<dynamic>?) ?? const [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(NotificationItemModel.fromJson)
        .toList();
  }

  /// 9. Riwayat Absensi Berpaginasi
  Future<Map<String, dynamic>> getHistory({
    required String startDate,
    required String endDate,
    int page = 1,
    int limit = 20,
  }) async {
    final uri = Uri.parse('${AbizarApiConfig.apiBaseUrl}/history').replace(
      queryParameters: {
        'start': startDate,
        'end': endDate,
        'page': '$page',
        'limit': '$limit',
      },
    );
    return _sendAuthorized((headers) => http.get(uri, headers: headers));
  }
}
