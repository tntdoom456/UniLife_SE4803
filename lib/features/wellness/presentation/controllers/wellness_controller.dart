import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/token_storage.dart';
import '../../data/models/quote_model.dart';
import '../../data/repositories/wellness_repository.dart';

class WellnessController extends GetxController {
  final WellnessRepository _repository = Get.find<WellnessRepository>();
  final TokenStorage _tokenStorage = Get.find<TokenStorage>();

  static const _cacheLastDateKey = 'wellness_last_date_v2';
  static const _cacheHistoryKey = 'wellness_history_v2';

  var selectedMood = ''.obs;
  var waterGlasses = 0.obs;
  final int targetWaterGlasses = 8; // Setara ±2 Liter

  var sleepHours = 7.0.obs;
  var sleepReminderActive = true.obs;

  var hadBreakfast = false.obs;
  var hadLunch = false.obs;
  var hadDinner = false.obs;

  var dailyNote = ''.obs;
  var historyLogs = <WellnessLogModel>[].obs;

  var isLoadingLogs = false.obs;
  var isSavingCheckIn = false.obs;
  var isOfflineCache = false.obs;

  Timer? _syncDebounce;

  var currentQuote = QuoteModel(
    text: 'Jangan biarkan tugas menumpuk menghalangi kebahagiaanmu hari ini. Istirahat sejenak bukanlah sebuah kegagalan.',
    author: 'Afirmasi UniLife',
  ).obs;
  var isLoadingQuote = false.obs;

  final List<QuoteModel> _fallbackQuotes = [
    QuoteModel(
      text: 'Kesehatanmu jauh lebih berharga daripada nilai sempurna. Istirahatlah sejenak agar pikiranmu kembali jernih.',
      author: 'Tips Kesehatan Kampus',
    ),
    QuoteModel(
      text: 'Produktif bukan berarti bekerja tanpa henti, melainkan tahu kapan tubuh butuh jeda dan hidrasi.',
      author: 'Afirmasi Mahasiswa',
    ),
    QuoteModel(
      text: 'Satu tugas selesai lebih baik daripada sepuluh tugas yang hanya dipikirkan dalam kecemasan.',
      author: 'Motivasi Harian',
    ),
  ];

  @override
  void onInit() {
    super.onInit();
    reloadAll();
    fetchDailyQuote();
  }

  @override
  void onClose() {
    _syncDebounce?.cancel();
    super.onClose();
  }

  /// Format standar API & database: YYYY-MM-DD
  String _todayApiDate() {
    final now = DateTime.now();
    return '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  int get _currentMealsCount =>
      (hadBreakfast.value ? 1 : 0) +
      (hadLunch.value ? 1 : 0) +
      (hadDinner.value ? 1 : 0);

  WellnessLogModel _buildTodayModel() {
    return WellnessLogModel(
      logDate: _todayApiDate(),
      mood: selectedMood.value.isEmpty ? 'Biasa' : selectedMood.value,
      waterGlasses: waterGlasses.value,
      sleepHours: sleepHours.value,
      sleepReminderActive: sleepReminderActive.value,
      hadBreakfast: hadBreakfast.value,
      hadLunch: hadLunch.value,
      hadDinner: hadDinner.value,
      mealsCount: _currentMealsCount,
      score: wellnessScore,
      note: dailyNote.value,
    );
  }

  void _applyTodayFromLog(WellnessLogModel log) {
    selectedMood.value = log.mood;
    waterGlasses.value = log.waterGlasses;
    sleepHours.value = log.sleepHours.clamp(2.0, 12.0);
    sleepReminderActive.value = log.sleepReminderActive;
    hadBreakfast.value = log.hadBreakfast;
    hadLunch.value = log.hadLunch;
    hadDinner.value = log.hadDinner;
    dailyNote.value = log.note;
  }

  void _resetTodayMetrics() {
    selectedMood.value = '';
    waterGlasses.value = 0;
    sleepHours.value = 7.0;
    sleepReminderActive.value = true;
    hadBreakfast.value = false;
    hadLunch.value = false;
    hadDinner.value = false;
    dailyNote.value = '';
  }

  void _upsertHistoryInMemory(WellnessLogModel log) {
    final idx = historyLogs.indexWhere((item) => item.logDate == log.logDate);
    if (idx != -1) {
      historyLogs[idx] = log;
    } else {
      historyLogs.insert(0, log);
    }
    historyLogs.sort((a, b) => b.logDate.compareTo(a.logDate));
    historyLogs.refresh();
  }

  // SKOR & ANALISIS BURNOUT
  int get wellnessScore {
    int moodScore = 12;
    switch (selectedMood.value) {
      case 'Semangat':
        moodScore = 25;
        break;
      case 'Senang':
        moodScore = 22;
        break;
      case 'Biasa':
        moodScore = 16;
        break;
      case 'Lelah':
        moodScore = 10;
        break;
      case 'Stres':
        moodScore = 5;
        break;
      default:
        moodScore = 12;
    }

    final waterRatio = (waterGlasses.value / targetWaterGlasses).clamp(
      0.0,
      1.0,
    );
    final int waterScore = (waterRatio * 25).round();

    int sleepScore;
    if (sleepHours.value >= 7 && sleepHours.value <= 9) {
      sleepScore = 25;
    } else if (sleepHours.value >= 5 && sleepHours.value < 7) {
      sleepScore = 15;
    } else if (sleepHours.value > 9) {
      sleepScore = 18;
    } else {
      sleepScore = (sleepHours.value * 2.5).round().clamp(0, 12);
    }

    final int mealScore = ((_currentMealsCount / 3) * 25).round();
    return (moodScore + waterScore + sleepScore + mealScore).clamp(0, 100);
  }

  String get burnoutStatus {
    final score = wellnessScore;
    if (score >= 80) return 'Kondisi Prima (Optimal)';
    if (score >= 60) return 'Cukup Baik (Tetap Jaga Pola)';
    if (score >= 40) return 'Waspada Kelelahan';
    return 'Risiko Burnout Tinggi!';
  }

  Color get burnoutColor {
    final score = wellnessScore;
    if (score >= 80) return Colors.greenAccent;
    if (score >= 60) return Colors.blueAccent;
    if (score >= 40) return Colors.orangeAccent;
    return Colors.redAccent;
  }

  String get healthRecommendation {
    if (selectedMood.value == 'Stres' || sleepHours.value < 5) {
      return 'Tubuhmu menunjukkan tanda kelelahan tinggi. Ambil jeda 15 menit dari layar laptop dan usahakan tidur lebih awal malam ini.';
    }
    if (waterGlasses.value < 4) {
      return 'Asupan air putihmu masih kurang dari setengah target. Minum 1 gelas air sekarang agar konsentrasimu saat kuliah tetap terjaga.';
    }
    if (!hadBreakfast.value && !hadLunch.value) {
      return 'Jangan lewatkan waktu makan di tengah padatnya tugas kuliah agar tidak memicu asam lambung atau kelelahan fisik.';
    }
    return 'Keseimbangan fisik dan mentalmu sangat baik hari ini! Pertahankan pola makan, hidrasi, dan istirahatmu.';
  }

  // PUBLIC REST API QUOTES (DENGAN FALLBACK OFFLINE)
  Future<void> fetchDailyQuote() async {
    isLoadingQuote.value = true;
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
    try {
      final request = await client
          .getUrl(Uri.parse('https://dummyjson.com/quotes/random'))
          .timeout(const Duration(seconds: 6));
      final response = await request.close().timeout(
        const Duration(seconds: 6),
      );

      if (response.statusCode == 200) {
        final body = await response
            .transform(utf8.decoder)
            .join()
            .timeout(const Duration(seconds: 6));
        final data = jsonDecode(body) as Map<String, dynamic>;
        currentQuote.value = QuoteModel.fromJson(data);
      } else {
        _useFallbackQuote();
      }
    } catch (_) {
      _useFallbackQuote();
    } finally {
      client.close(force: true);
      isLoadingQuote.value = false;
    }
  }

  void _useFallbackQuote() {
    final index = DateTime.now().second % _fallbackQuotes.length;
    currentQuote.value = _fallbackQuotes[index];
  }

  // INTERAKSI HARIAN (SIMPAN LOKAL + AUTO-SYNC DEBOUNCE KE BACKEND)
  void setMood(String mood) {
    selectedMood.value = mood;
    _onMetricChanged();
  }

  void addWater() {
    if (waterGlasses.value < 16) {
      waterGlasses.value++;
      _onMetricChanged();
    }
  }

  void removeWater() {
    if (waterGlasses.value > 0) {
      waterGlasses.value--;
      _onMetricChanged();
    }
  }

  void updateSleepHours(double hours) {
    sleepHours.value = hours;
    _onMetricChanged();
  }

  void toggleSleepReminder(bool val) {
    sleepReminderActive.value = val;
    _onMetricChanged();
  }

  void toggleMeal(int mealIndex, bool val) {
    if (mealIndex == 0) hadBreakfast.value = val;
    if (mealIndex == 1) hadLunch.value = val;
    if (mealIndex == 2) hadDinner.value = val;
    _onMetricChanged();
  }

  static const _cacheTodayStateKey = 'wellness_today_state_v2';
  void _onMetricChanged() {
    _syncDebounce?.cancel();
    _syncDebounce = Timer(const Duration(milliseconds: 700), () async {
      await saveDailyState();
      await _syncTodaySilently();
    });
  }

  Future<void> _syncTodaySilently() async {
    try {
      if (!await _tokenStorage.hasToken()) return;
      final saved = await _repository.upsertLog(_buildTodayModel());
      _upsertHistoryInMemory(saved);
      isOfflineCache.value = false;
      await saveDailyState();
    } catch (e) {
      isOfflineCache.value = true;
      debugPrint('Auto-sync wellness tertunda (offline/error): $e');
    }
  }

  // CRUD WELLNESS KE BACKEND NESTJS
  Future<void> reloadAll() async {
    await loadWellnessData();
  }

  Future<void> loadWellnessData() async {
    isLoadingLogs.value = true;
    final today = _todayApiDate();

    try {
      if (await _tokenStorage.hasToken()) {
        final remoteLogs = await _repository.getLogs(limit: 30);
        historyLogs.value = remoteLogs;
        isOfflineCache.value = false;

        final todayRemote = remoteLogs.firstWhereOrNull(
          (log) => log.logDate == today,
        );
        if (todayRemote != null) {
          _applyTodayFromLog(todayRemote);
        } else {
          _resetTodayMetrics();
        }
        await saveDailyState();
        return;
      }

      await _loadFromLocalCache();
    } catch (e) {
      debugPrint('Gagal memuat wellness dari server, pakai cache lokal: $e');
      isOfflineCache.value = true;
      await _loadFromLocalCache();
    } finally {
      isLoadingLogs.value = false;
    }
  }

  Future<bool> saveDailyCheckInLog(String noteText) async {
    _syncDebounce?.cancel();
    dailyNote.value = noteText.trim();
    isSavingCheckIn.value = true;

    try {
      final saved = await _repository.upsertLog(_buildTodayModel());
      _applyTodayFromLog(saved);
      _upsertHistoryInMemory(saved);
      isOfflineCache.value = false;
      await saveDailyState();

      Get.snackbar(
        'Tersimpan',
        'Check-in kesehatan (${saved.displayDate}) tersimpan ke server.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Gagal Menyimpan Check-In',
        ApiClient.extractErrorMessage(e),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isSavingCheckIn.value = false;
    }
  }

  Future<bool> deleteLogByDate(String logDate) async {
    try {
      await _repository.deleteLogByDate(logDate);
      historyLogs.removeWhere((log) => log.logDate == logDate);
      if (logDate == _todayApiDate()) {
        _resetTodayMetrics();
      }
      await saveDailyState();

      Get.snackbar(
        'Terhapus',
        'Riwayat wellness $logDate berhasil dihapus.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Gagal Menghapus Riwayat',
        ApiClient.extractErrorMessage(e),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  // CACHE LOKAL & PEMBERSIHAN SAAT LOGOUT
  Future<void> saveDailyState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final statePayload = {
        'logDate': _todayApiDate(),
        'mood': selectedMood.value,
        'waterGlasses': waterGlasses.value,
        'sleepHours': sleepHours.value,
        'sleepReminderActive': sleepReminderActive.value,
        'hadBreakfast': hadBreakfast.value,
        'hadLunch': hadLunch.value,
        'hadDinner': hadDinner.value,
        'note': dailyNote.value,
        'history': historyLogs.map((e) => e.toMap()).toList(),
      };
      await prefs.setString(_cacheTodayStateKey, jsonEncode(statePayload));
    } catch (e) {
      debugPrint('Gagal menyimpan cache wellness lokal: $e');
    }
  }

  Future<void> _loadFromLocalCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheTodayStateKey);
      if (raw == null) {
        _resetTodayMetrics();
        historyLogs.clear();
        return;
      }

      final map = Map<String, dynamic>.from(jsonDecode(raw));
      final savedDate = map['logDate']?.toString();
      final today = _todayApiDate();

      final rawHistory = map['history'] as List? ?? [];
      historyLogs.value = rawHistory
          .map(
            (item) => WellnessLogModel.fromMap(Map<String, dynamic>.from(item)),
          )
          .toList();

      sleepReminderActive.value = map['sleepReminderActive'] == true;

      if (savedDate == today) {
        selectedMood.value = map['mood']?.toString() ?? '';
        waterGlasses.value = (map['waterGlasses'] as num?)?.toInt() ?? 0;
        sleepHours.value = (map['sleepHours'] as num?)?.toDouble() ?? 7.0;
        hadBreakfast.value = map['hadBreakfast'] == true;
        hadLunch.value = map['hadLunch'] == true;
        hadDinner.value = map['hadDinner'] == true;
        dailyNote.value = map['note']?.toString() ?? '';
      } else {
        _resetTodayMetrics();
      }
    } catch (e) {
      debugPrint('Gagal memuat cache wellness lokal: $e');
      _resetTodayMetrics();
    }
  }

  Future<void> clearLocalState() async {
    _syncDebounce?.cancel();
    _resetTodayMetrics();
    historyLogs.clear();
    isOfflineCache.value = false;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cacheTodayStateKey);
    await prefs.remove(_cacheLastDateKey);
    await prefs.remove(_cacheHistoryKey);
  }
}
