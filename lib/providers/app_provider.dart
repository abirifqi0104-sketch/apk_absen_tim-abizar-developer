import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/utils/date_helper.dart';
import '../core/utils/device_helper.dart';
import '../core/utils/location_helper.dart';
import '../data/models/attendance_models.dart';
import '../data/models/task_models.dart';
import '../data/services/attendance_api_service.dart';

class AppProvider extends ChangeNotifier {
  late final AbizarApiService _api;
  StreamSubscription<AuthState>? _authSub;

  AppProvider() {
    _api = AbizarApiService(onUnauthorized: _handleUnauthorized);
    _authSub = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (data.event == AuthChangeEvent.signedOut) {
        _clearData();
        notifyListeners();
      }
    });
    _initAppVersion();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  // Auth
  bool get isAuthenticated =>
      Supabase.instance.client.auth.currentSession != null;
  String? authError;
  bool isAuthLoading = false;

  // App version
  String installedAppVersion = '1.0.0';

  // Config / Beranda
  AppConfigData? config;
  bool isLoadingConfig = false;
  String? configError;
  String selectedWorkMode = 'WFO'; // WFO | WFH

  // Calendar / Kehadiran
  DateTime focusedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  String? selectedDateIso;
  CalendarData? calendar;
  bool isLoadingCalendar = false;
  String? calendarError;

  // Tasks / Penugasan
  TasksBoardData? tasksBoard;
  String? selectedProjectId;
  bool isLoadingTasks = false;
  String? tasksError;

  // Notifications
  List<NotificationItemModel> notifications = [];
  bool isLoadingNotifications = false;
  String? notificationsError;

  Future<void> _initAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      installedAppVersion = info.version;
      notifyListeners();
    } catch (_) {}
  }

  bool get hasApkUpdate {
    final settings = config?.settings;
    if (settings == null) return false;
    if (settings.apkDownloadUrl.trim().isEmpty) return false;
    return DateHelper.isNewerVersion(settings.apkVersion, installedAppVersion);
  }

  void _handleUnauthorized() {
    _clearData();
    notifyListeners();
  }

  void _clearData() {
    config = null;
    calendar = null;
    tasksBoard = null;
    notifications = [];
    configError = null;
    calendarError = null;
    tasksError = null;
    notificationsError = null;
    selectedProjectId = null;
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    isAuthLoading = true;
    authError = null;
    notifyListeners();

    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      // Verify account against attendance-api/config immediately
      await loadConfig(force: true);
      if (configError != null && !isAuthenticated) {
        authError = configError;
        isAuthLoading = false;
        notifyListeners();
        return false;
      }

      // MainShell.initState() -> bootstrapAfterAuth() will load calendar & tasks once
      isAuthLoading = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      authError = _mapSupabaseAuthError(e.message);
      isAuthLoading = false;
      notifyListeners();
      return false;
    } on ApiException catch (e) {
      if (e.shouldForceLogout) {
        await Supabase.instance.client.auth.signOut(scope: SignOutScope.local);
        _clearData();
      }
      authError = e.message;
      isAuthLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      authError = 'Gagal masuk. Periksa koneksi internet Anda.';
      isAuthLoading = false;
      notifyListeners();
      return false;
    }
  }

  String _mapSupabaseAuthError(String msg) {
    final lower = msg.toLowerCase();
    if (lower.contains('invalid login credentials')) {
      return 'Email atau kata sandi salah. Silakan periksa kembali.';
    }
    if (lower.contains('email not confirmed')) {
      return 'Email akun belum terverifikasi. Hubungi Admin.';
    }
    if (lower.contains('network') || lower.contains('socket')) {
      return 'Tidak ada koneksi internet. Periksa jaringan Anda.';
    }
    return msg;
  }

  Future<void> logout() async {
    try {
      await Supabase.instance.client.auth.signOut(scope: SignOutScope.local);
    } catch (_) {}
    _clearData();
    notifyListeners();
  }

  /// Safe startup session check called by SplashScreen.
  /// Uses single-flight getValidAccessToken() and NEVER logs out when offline.
  Future<bool> checkStartupSession() async {
    if (!isAuthenticated) return false;
    try {
      final token = await _api.getValidAccessToken();
      if (token == null || token.isEmpty) {
        await logout();
        return false;
      }
      return true;
    } on ApiException {
      // Offline / transient network timeout: keep user signed in!
      return isAuthenticated;
    } catch (_) {
      return isAuthenticated;
    }
  }

  /// Called on cold start after auth. Waits for valid/refreshed JWT first
  /// via single-flight lock before hitting /config, /calendar, and /tasks.
  Future<void> bootstrapAfterAuth() async {
    if (!isAuthenticated) return;
    try {
      await _api.getValidAccessToken();
    } on ApiException catch (e) {
      // Offline / network timeout: do NOT logout — show friendly error + retry
      configError = e.message;
      notifyListeners();
      return;
    }

    await loadConfig(force: true);
    if (isAuthenticated) {
      final serverDate = DateTime.tryParse(config?.serverDate ?? '');
      if (serverDate != null) {
        focusedMonth = DateTime(serverDate.year, serverDate.month);
        selectedDateIso = config!.serverDate;
      } else {
        selectedDateIso = DateHelper.formatIsoDate(DateTime.now());
      }
      await Future.wait([
        loadCalendar(focusedMonth),
        loadTasks(),
      ]);
    }
  }

  /// Called when app returns from background (AppLifecycleState.resumed).
  /// Ensures JWT is refreshed safely before refreshing config data.
  Future<void> onAppResumed() async {
    if (!isAuthenticated) return;
    try {
      final token = await _api.getValidAccessToken();
      if (token == null || token.isEmpty) {
        await logout();
        return;
      }
      await loadConfig(force: true);
    } on ApiException {
      // Keep user signed in on transient network errors when resuming
    } catch (_) {}
  }

  void setSelectedWorkMode(String mode) {
    final allowed = config?.settings.defaultWorkMode ?? 'HYBRID';
    if (allowed == 'WFO') {
      selectedWorkMode = 'WFO';
    } else if (allowed == 'WFH') {
      selectedWorkMode = 'WFH';
    } else {
      selectedWorkMode = mode.toUpperCase() == 'WFH' ? 'WFH' : 'WFO';
    }
    notifyListeners();
  }

  Future<void> loadConfig({bool force = false}) async {
    if (!isAuthenticated) return;
    if (isLoadingConfig && !force) return;

    isLoadingConfig = true;
    configError = null;
    notifyListeners();

    try {
      final data = await _api.getConfig();
      config = data;
      final defaultMode = data.settings.defaultWorkMode;
      if (defaultMode == 'WFO') {
        selectedWorkMode = 'WFO';
      } else if (defaultMode == 'WFH') {
        selectedWorkMode = 'WFH';
      } else if (selectedWorkMode != 'WFO' && selectedWorkMode != 'WFH') {
        selectedWorkMode = 'WFO';
      }

      selectedDateIso ??= data.serverDate.isNotEmpty
          ? data.serverDate
          : DateHelper.formatIsoDate(DateTime.now());
    } on ApiException catch (e) {
      configError = e.message;
      if (e.shouldForceLogout) {
        await logout();
        rethrow;
      }
    } catch (_) {
      configError = 'Gagal memuat konfigurasi. Periksa koneksi internet Anda.';
    } finally {
      isLoadingConfig = false;
      notifyListeners();
    }
  }

  Future<void> loadCalendar(DateTime month) async {
    if (!isAuthenticated) return;
    focusedMonth = DateTime(month.year, month.month);
    isLoadingCalendar = true;
    calendarError = null;
    notifyListeners();

    try {
      final ym = DateHelper.formatYearMonth(focusedMonth);
      final data = await _api.getCalendar(month: ym);
      calendar = data;

      // Keep selectedDateIso within focused month if possible, otherwise pick todayDate or 1st
      if (selectedDateIso == null || !selectedDateIso!.startsWith(ym)) {
        if (data.todayDate.startsWith(ym)) {
          selectedDateIso = data.todayDate;
        } else {
          selectedDateIso = '$ym-01';
        }
      }
    } on ApiException catch (e) {
      calendarError = e.message;
    } catch (e) {
      calendarError = 'Gagal memuat kalender kehadiran.';
    } finally {
      isLoadingCalendar = false;
      notifyListeners();
    }
  }

  void selectCalendarDate(String isoDate) {
    selectedDateIso = isoDate;
    notifyListeners();
  }

  Future<void> changeCalendarMonth(int deltaMonths) async {
    final next = DateTime(focusedMonth.year, focusedMonth.month + deltaMonths);
    await loadCalendar(next);
  }

  Future<ScanResultData> submitQrScan({
    required String qrPayload,
    String? notes,
  }) async {
    final settings = config?.settings;
    final workMode = selectedWorkMode;
    final requireGps = (settings?.requireGpsForWfo == true) && workMode == 'WFO';

    final device = await DeviceHelper.getDeviceIdentity();
    final location = await LocationHelper.getCurrentLocation(
      requiredForRequest: requireGps,
    );

    if (location.isMocked) {
      throw ApiException(
        code: 'MOCK_LOCATION_DETECTED',
        message: location.error ??
            'Terdeteksi lokasi palsu (Fake GPS). Nonaktifkan lokasi palsu terlebih dahulu.',
        statusCode: 403,
      );
    }

    if (requireGps && !location.hasLocation) {
      throw ApiException(
        code: 'GPS_REQUIRED',
        message: location.error ??
            'Lokasi GPS wajib diaktifkan untuk presensi WFO.',
        statusCode: 400,
      );
    }

    final result = await _api.submitScan(
      qrPayload: qrPayload,
      workMode: workMode,
      intent: 'AUTO',
      lat: location.lat,
      lng: location.lng,
      deviceId: device.deviceId,
      deviceName: device.deviceName,
      notes: notes,
    );

    // Refresh home and calendar in background
    await Future.wait([
      loadConfig(force: true),
      loadCalendar(focusedMonth),
    ]);

    return result;
  }

  Future<ScanResultData> submitWfhAttendance({String? notes}) async {
    final device = await DeviceHelper.getDeviceIdentity();
    final location = await LocationHelper.getCurrentLocation(
      requiredForRequest: false,
    );

    if (location.isMocked) {
      throw ApiException(
        code: 'MOCK_LOCATION_DETECTED',
        message: location.error ??
            'Terdeteksi lokasi palsu (Fake GPS). Nonaktifkan lokasi palsu terlebih dahulu.',
        statusCode: 403,
      );
    }

    final result = await _api.submitWfh(
      intent: 'AUTO',
      lat: location.lat,
      lng: location.lng,
      deviceId: device.deviceId,
      deviceName: device.deviceName,
      notes: notes,
    );

    await Future.wait([
      loadConfig(force: true),
      loadCalendar(focusedMonth),
    ]);

    return result;
  }

  Future<void> loadTasks({String? projectId}) async {
    if (!isAuthenticated) return;
    if (projectId != null) {
      selectedProjectId = projectId.isEmpty ? null : projectId;
    }

    isLoadingTasks = true;
    tasksError = null;
    notifyListeners();

    try {
      tasksBoard = await _api.getTasks(projectId: selectedProjectId);
    } on ApiException catch (e) {
      tasksError = e.message;
    } catch (e) {
      tasksError = 'Gagal memuat papan penugasan.';
    } finally {
      isLoadingTasks = false;
      notifyListeners();
    }
  }

  Future<void> createTask({
    String? projectId,
    required String judul,
    String catatan = '',
    required String column,
    required String priority,
    String tag = 'Fitur',
    String? dueDate,
  }) async {
    await _api.createTask(
      projectId: projectId ?? selectedProjectId,
      judul: judul,
      catatan: catatan,
      column: column,
      priority: priority,
      tag: tag,
      dueDate: dueDate,
    );
    await Future.wait([
      loadTasks(),
      loadConfig(force: true),
    ]);
  }

  Future<void> updateTask({
    required String cardId,
    String? column,
    String? judul,
    String? catatan,
    String? priority,
    String? dueDate,
    List<ChecklistItemModel>? checklist,
  }) async {
    await _api.updateTask(
      cardId: cardId,
      column: column,
      judul: judul,
      catatan: catatan,
      priority: priority,
      dueDate: dueDate,
      checklist: checklist?.map((e) => e.toJson()).toList(),
    );
    await Future.wait([
      loadTasks(),
      loadConfig(force: true),
    ]);
  }

  Future<void> loadNotifications() async {
    if (!isAuthenticated) return;
    isLoadingNotifications = true;
    notificationsError = null;
    notifyListeners();

    try {
      notifications = await _api.getNotifications();
    } on ApiException catch (e) {
      notificationsError = e.message;
    } catch (_) {
      notificationsError = 'Gagal memuat notifikasi.';
    } finally {
      isLoadingNotifications = false;
      notifyListeners();
    }
  }
}
