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
  final void Function()? onUnauthorized;

  AbizarApiService({this.onUnauthorized});

  Map<String, String> _headers() {
    final token =
        Supabase.instance.client.auth.currentSession?.accessToken ?? '';
    return {
      'Content-Type': 'application/json',
      'apikey': AbizarApiConfig.supabaseAnonKey,
      'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>> _handleResponse(http.Response res) async {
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

    if (res.statusCode == 401 || code == 'UNAUTHORIZED') {
      onUnauthorized?.call();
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

  Future<Map<String, dynamic>> _request(
    Future<http.Response> Function() call,
  ) async {
    try {
      final res = await call().timeout(const Duration(seconds: 25));
      return await _handleResponse(res);
    } on ApiException {
      rethrow;
    } on SocketException {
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
    } catch (e) {
      throw ApiException(
        code: 'UNEXPECTED_ERROR',
        message: 'Gagal terhubung ke server: $e',
        statusCode: 0,
      );
    }
  }

  /// 1. Beranda & Profile (6-box Rekap Presensi + setting WFO/WFH + status hari ini)
  Future<AppConfigData> getConfig() async {
    final json = await _request(
      () => http.get(
        Uri.parse('${AbizarApiConfig.apiBaseUrl}/config'),
        headers: _headers(),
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
    final json = await _request(() => http.get(uri, headers: _headers()));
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
    final json = await _request(
      () => http.post(
        Uri.parse('${AbizarApiConfig.apiBaseUrl}/scan'),
        headers: _headers(),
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
    final json = await _request(
      () => http.post(
        Uri.parse('${AbizarApiConfig.apiBaseUrl}/wfh'),
        headers: _headers(),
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
      queryParameters:
          projectId != null && projectId.isNotEmpty ? {'projectId': projectId} : null,
    );
    final json = await _request(() => http.get(uri, headers: _headers()));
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
    await _request(
      () => http.post(
        Uri.parse('${AbizarApiConfig.apiBaseUrl}/tasks'),
        headers: _headers(),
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
    await _request(
      () => http.patch(
        Uri.parse('${AbizarApiConfig.apiBaseUrl}/tasks'),
        headers: _headers(),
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
    final json = await _request(
      () => http.get(
        Uri.parse('${AbizarApiConfig.apiBaseUrl}/notifications'),
        headers: _headers(),
      ),
    );
    final data = (json['data'] as Map<String, dynamic>?) ?? const {};
    final items = (data['items'] as List<dynamic>?) ?? const [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(NotificationItemModel.fromJson)
        .toList();
  }
}
