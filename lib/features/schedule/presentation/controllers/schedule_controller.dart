import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/token_storage.dart';
import '../../data/models/schedule_model.dart';
import '../../data/repositories/schedule_repository.dart';

class ScheduleDataSource extends CalendarDataSource {
  ScheduleDataSource(List<Appointment> data) {
    appointments = List<Appointment>.from(data);
  }

  void setAppointments(List<Appointment> newData) {
    appointments = List<Appointment>.from(newData);
    notifyListeners(CalendarDataSourceAction.reset, appointments!);
  }
}

class ConflictDetail {
  final Appointment existingAppointment;
  final List<DateTime> conflictDates;

  ConflictDetail({
    required this.existingAppointment,
    required this.conflictDates,
  });
}

class ScheduleController extends GetxController {
  final ScheduleRepository _repository = Get.find<ScheduleRepository>();
  final TokenStorage _tokenStorage = Get.find<TokenStorage>();

  static const _cacheSchedulesKey = 'daftar_jadwal_v2';
  static const _cacheTagsKey = 'daftar_tag_kustom_v2';

  var jadwal = <Appointment>[].obs;
  var isLoading = true.obs;
  var isOfflineCache = false.obs;

  final ScheduleDataSource calendarDataSource = ScheduleDataSource(const []);

  static const List<String> defaultCategories = [
    'Kuliah',
    'Rapat',
    'Organisasi',
    'Tugas',
    'Lainnya',
  ];

  var categories = <String>[
    'Kuliah',
    'Rapat',
    'Organisasi',
    'Tugas',
    'Lainnya',
  ].obs;

  var customCategoryColors = <String, int>{}.obs;
  final Map<String, String> _customTagIds = <String, String>{};
  var selectedCategoryFilter = 'Semua'.obs;

  var timeIntervalHeight = 60.0.obs;
  var showFilterBar = true.obs;

  final Set<String> _conflictingSlotKeys = <String>{};

  static const List<Color> customColorPalette = [
    Colors.cyan,
    Colors.amber,
    Colors.indigoAccent,
    Colors.lightGreen,
    Colors.deepOrangeAccent,
    Colors.purpleAccent,
  ];

  @override
  void onInit() {
    super.onInit();
    reloadAll();
  }

  /// Dipanggil saat startup, tombol refresh, atau setelah login akun baru
  Future<void> reloadAll() async {
    await muatKategoriKustom();
    await muatJadwal();
  }

  /// Dipanggil saat logout agar data akun lama tidak terbawa ke akun berikutnya
  Future<void> clearLocalState() async {
    jadwal.clear();
    _conflictingSlotKeys.clear();
    _customTagIds.clear();
    customCategoryColors.clear();
    categories.value = [...defaultCategories];
    selectedCategoryFilter.value = 'Semua';
    isOfflineCache.value = false;
    _perbaruiDataSource();

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cacheSchedulesKey);
    await prefs.remove(_cacheTagsKey);
    await prefs.remove('daftar_jadwal');
    await prefs.remove('daftar_tag_kustom');
    await prefs.remove('warna_tag_kustom');
  }

  // MANAJEMEN TAG / KATEGORI
  Color getCategoryColor(String? category) {
    switch (category) {
      case 'Kuliah':
        return Colors.deepPurpleAccent;
      case 'Rapat':
        return Colors.blueAccent;
      case 'Organisasi':
        return Colors.teal;
      case 'Tugas':
        return Colors.orangeAccent;
      case 'Lainnya':
        return Colors.blueGrey;
      default:
        if (category != null && customCategoryColors.containsKey(category)) {
          return Color(customCategoryColors[category]!);
        }
        return Colors.pinkAccent;
    }
  }

  IconData getCategoryIcon(String? category) {
    switch (category) {
      case 'Kuliah':
        return Icons.school_rounded;
      case 'Rapat':
        return Icons.groups_rounded;
      case 'Organisasi':
        return Icons.handshake_rounded;
      case 'Tugas':
        return Icons.assignment_rounded;
      case 'Lainnya':
        return Icons.label_outline_rounded;
      default:
        return Icons.local_offer_rounded;
    }
  }

  bool isDefaultCategory(String cat) => defaultCategories.contains(cat);

  void setCategoryFilter(String cat) {
    if (selectedCategoryFilter.value == cat) return;
    selectedCategoryFilter.value = cat;
    _perbaruiDataSource();
  }

  void _perbaruiDataSource() {
    calendarDataSource.setAppointments(filteredJadwal);
  }

  void _applyTagsList(List<CustomTagModel> tags) {
    _customTagIds.clear();
    final newColors = <String, int>{};
    final merged = <String>[...defaultCategories];

    for (final tag in tags) {
      if (tag.name.isEmpty) continue;
      _customTagIds[tag.name] = tag.id;
      newColors[tag.name] = tag.colorValue;
      if (!merged.contains(tag.name)) {
        merged.add(tag.name);
      }
    }

    customCategoryColors.value = newColors;
    categories.value = merged;
  }

  Future<void> _simpanCacheTags(List<CustomTagModel> tags) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(tags.map((t) => t.toMap()).toList());
    await prefs.setString(_cacheTagsKey, encoded);
  }

  Future<void> _muatCacheTags() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cacheTagsKey);
    if (raw == null) return;

    final list = jsonDecode(raw) as List;
    final tags = list
        .map((e) => CustomTagModel.fromMap(Map<String, dynamic>.from(e)))
        .toList();
    _applyTagsList(tags);
  }

  Future<void> muatKategoriKustom() async {
    try {
      if (await _tokenStorage.hasToken()) {
        final remoteTags = await _repository.getCustomTags();
        _applyTagsList(remoteTags);
        await _simpanCacheTags(remoteTags);
        return;
      }
      await _muatCacheTags();
    } catch (e) {
      debugPrint('Gagal memuat tag dari server, pakai cache: $e');
      await _muatCacheTags();
    }
  }

  Future<bool> tambahKategoriKustom(String namaTag, Color warna) async {
    final clean = namaTag.trim();
    if (clean.isEmpty) return false;

    final sudahAda = categories.any(
      (c) => c.toLowerCase() == clean.toLowerCase(),
    );
    if (sudahAda) {
      Get.snackbar('Perhatian', 'Tag "$clean" sudah ada.');
      return false;
    }

    try {
      final created = await _repository.createCustomTag(
        name: clean,
        colorHex: CustomTagModel.colorToHex(warna),
      );

      _customTagIds[created.name] = created.id;
      categories.add(created.name);
      customCategoryColors[created.name] = created.colorValue;
      categories.refresh();
      customCategoryColors.refresh();

      await _simpanCacheTags(
        _customTagIds.entries
            .map(
              (e) => CustomTagModel(
                id: e.value,
                name: e.key,
                colorHex: CustomTagModel.colorToHex(
                  Color(customCategoryColors[e.key] ?? warna.toARGB32()),
                ),
              ),
            )
            .toList(),
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Gagal Menambah Tag',
        ApiClient.extractErrorMessage(e),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  Future<void> hapusKategoriKustom(String namaTag) async {
    if (defaultCategories.contains(namaTag)) return;

    final tagId = _customTagIds[namaTag];
    if (tagId == null || tagId.isEmpty) return;

    try {
      await _repository.deleteCustomTag(tagId);

      _customTagIds.remove(namaTag);
      categories.remove(namaTag);
      customCategoryColors.remove(namaTag);
      if (selectedCategoryFilter.value == namaTag) {
        selectedCategoryFilter.value = 'Semua';
        _perbaruiDataSource();
      }
      categories.refresh();
      customCategoryColors.refresh();

      await _simpanCacheTags(
        _customTagIds.entries
            .map(
              (e) => CustomTagModel(
                id: e.value,
                name: e.key,
                colorHex: CustomTagModel.colorToHex(
                  Color(
                    customCategoryColors[e.key] ?? Colors.pinkAccent.toARGB32(),
                  ),
                ),
              ),
            )
            .toList(),
      );
    } catch (e) {
      Get.snackbar(
        'Gagal Menghapus Tag',
        ApiClient.extractErrorMessage(e),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // FORMAT TANGGAL & ATURAN PERULANGAN VALID
  static const List<String> _namaHari = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const List<String> _namaBulanSingkat = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static const List<String> _rruleWeekDays = [
    'MO',
    'TU',
    'WE',
    'TH',
    'FR',
    'SA',
    'SU',
  ];

  static String? buildRecurrenceRule(
    String freq,
    DateTime startTime,
    int count,
  ) {
    if (freq == 'NONE') return null;
    final countPart = count > 0 ? ';COUNT=$count' : '';
    switch (freq) {
      case 'DAILY':
        return 'FREQ=DAILY;INTERVAL=1$countPart';
      case 'WEEKLY':
        final dayCode = _rruleWeekDays[startTime.weekday - 1];
        return 'FREQ=WEEKLY;INTERVAL=1;BYDAY=$dayCode$countPart';
      case 'MONTHLY':
        return 'FREQ=MONTHLY;BYMONTHDAY=${startTime.day};INTERVAL=1$countPart';
      default:
        return null;
    }
  }

  static String? normalizeRecurrenceRule(String? rule, DateTime startTime) {
    if (rule == null || rule.trim().isEmpty) return null;
    String fixed = rule.trim();

    if (fixed.contains('FREQ=WEEKLY') && !fixed.contains('BYDAY=')) {
      final dayCode = _rruleWeekDays[startTime.weekday - 1];
      fixed = '$fixed;BYDAY=$dayCode';
    } else if (fixed.contains('FREQ=MONTHLY') &&
        !fixed.contains('BYMONTHDAY=') &&
        !fixed.contains('BYDAY=')) {
      fixed = '$fixed;BYMONTHDAY=${startTime.day}';
    }
    return fixed;
  }

  static String formatTanggalLengkap(DateTime dt) {
    final hari = _namaHari[dt.weekday - 1];
    final bulan = _namaBulanSingkat[dt.month - 1];
    return '$hari, ${dt.day} $bulan ${dt.year}';
  }

  static String formatRelatifHariIni(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(dt.year, dt.month, dt.day);
    final diff = target.difference(today).inDays;

    if (diff == 0) return 'Hari Ini';
    if (diff == 1) return 'Besok';
    if (diff == -1) return 'Kemarin';
    if (diff > 1) return '$diff hari lagi';
    return '${diff.abs()} hari lalu';
  }

  static String describeRecurrence(String? rule, {DateTime? startTime}) {
    if (rule == null || rule.isEmpty) return 'Tidak berulang (Sekali saja)';

    final hari = startTime != null ? _namaHari[startTime.weekday - 1] : '';
    String freqText = 'Berulang';
    if (rule.contains('FREQ=DAILY')) {
      freqText = 'Setiap Hari';
    } else if (rule.contains('FREQ=WEEKLY')) {
      freqText = hari.isNotEmpty ? 'Setiap hari $hari' : 'Setiap Minggu';
    } else if (rule.contains('FREQ=MONTHLY')) {
      freqText = startTime != null
          ? 'Setiap tgl ${startTime.day}'
          : 'Setiap Bulan';
    }

    final countMatch = RegExp(r'COUNT=(\d+)').firstMatch(rule);
    final countText = countMatch != null
        ? '${countMatch.group(1)}x'
        : 'Terus-menerus';

    if (startTime != null) {
      return '$freqText ($countText), mulai ${formatTanggalLengkap(startTime)}';
    }
    return '$freqText ($countText)';
  }

  static DateTime? estimateEndDate(DateTime start, String freq, int count) {
    if (freq == 'NONE' || count <= 0) return null;
    final steps = count - 1;
    switch (freq) {
      case 'DAILY':
        return DateTime(start.year, start.month, start.day + steps);
      case 'WEEKLY':
        return DateTime(start.year, start.month, start.day + (steps * 7));
      case 'MONTHLY':
        return DateTime(start.year, start.month + steps, start.day);
      default:
        return null;
    }
  }

  // FILTER & KONTROL ZOOM
  List<Appointment> get filteredJadwal {
    if (selectedCategoryFilter.value == 'Semua') {
      return jadwal.toList();
    }
    return jadwal
        .where((j) => (j.notes ?? 'Lainnya') == selectedCategoryFilter.value)
        .toList();
  }

  void zoomIn() {
    timeIntervalHeight.value = (timeIntervalHeight.value + 15.0).clamp(
      30.0,
      140.0,
    );
  }

  void zoomOut() {
    timeIntervalHeight.value = (timeIntervalHeight.value - 15.0).clamp(
      30.0,
      140.0,
    );
  }

  void setZoomHeight(double height) {
    final clamped = height.clamp(30.0, 140.0);
    if ((clamped - timeIntervalHeight.value).abs() >= 4.0) {
      timeIntervalHeight.value = clamped;
    }
  }

  void resetZoom() {
    timeIntervalHeight.value = 60.0;
  }

  void toggleFilterBar() {
    showFilterBar.value = !showFilterBar.value;
  }

  int get zoomPercentage => ((timeIntervalHeight.value / 60.0) * 100).round();

  // KONVERSI MODEL <-> APPOINTMENT & SINKRONISASI BACKEND
  Appointment _modelToAppointment(ScheduleModel model) {
    final endTime = model.endTime.isAfter(model.startTime)
        ? model.endTime
        : model.startTime.add(const Duration(hours: 1));

    return Appointment(
      id: model.id,
      startTime: model.startTime,
      endTime: endTime,
      subject: model.subject,
      location: model.location,
      notes: model.category,
      color: getCategoryColor(model.category),
      recurrenceRule: normalizeRecurrenceRule(
        model.recurrenceRule,
        model.startTime,
      ),
    );
  }

  ScheduleModel _appointmentToModel(Appointment appt) {
    return ScheduleModel(
      id: appt.id?.toString() ?? '',
      subject: appt.subject,
      location: appt.location ?? '',
      category: appt.notes ?? 'Lainnya',
      startTime: appt.startTime,
      endTime: appt.endTime,
      recurrenceRule: normalizeRecurrenceRule(
        appt.recurrenceRule,
        appt.startTime,
      ),
    );
  }

  Future<void> muatJadwal() async {
    isLoading.value = true;
    try {
      if (await _tokenStorage.hasToken()) {
        final remoteSchedules = await _repository.getSchedules();
        jadwal.value = remoteSchedules.map(_modelToAppointment).toList();
        isOfflineCache.value = false;
        await simpanKeLokal();
      } else {
        await _muatDariCacheLokal();
      }
    } catch (e) {
      debugPrint('Gagal memuat jadwal dari server, pakai cache lokal: $e');
      isOfflineCache.value = true;
      await _muatDariCacheLokal();
    } finally {
      _perbaruiCacheBentrok();
      _perbaruiDataSource();
      isLoading.value = false;
    }
  }

  Future<void> _muatDariCacheLokal() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_cacheSchedulesKey);
    if (data == null) {
      jadwal.clear();
      return;
    }

    final daftar = jsonDecode(data) as List;
    jadwal.value = daftar
        .map(
          (item) => _modelToAppointment(
            ScheduleModel.fromMap(Map<String, dynamic>.from(item)),
          ),
        )
        .toList();
  }

  Future<void> simpanKeLokal() async {
    final prefs = await SharedPreferences.getInstance();
    final data = jadwal.map((j) => _appointmentToModel(j).toMap()).toList();
    await prefs.setString(_cacheSchedulesKey, jsonEncode(data));
  }

  Appointment findMasterAppointment(Appointment tapped) {
    return jadwal.firstWhere(
      (j) =>
          (j.id != null &&
              (j.id == tapped.id || j.id == tapped.recurrenceId)) ||
          (j.subject == tapped.subject &&
              j.location == tapped.location &&
              j.notes == tapped.notes &&
              j.recurrenceRule == tapped.recurrenceRule &&
              j.startTime.hour == tapped.startTime.hour &&
              j.startTime.minute == tapped.startTime.minute),
      orElse: () => tapped,
    );
  }

  // DETEKSI BENTROK
  String _makeSlotKey(Object? idOrSubject, DateTime startTime) {
    return '$idOrSubject|${startTime.year}-${startTime.month}-${startTime.day}-${startTime.hour}-${startTime.minute}';
  }

  int _dateKey(DateTime dt) => dt.year * 10000 + dt.month * 100 + dt.day;

  void _perbaruiCacheBentrok() {
    _conflictingSlotKeys.clear();
    if (jadwal.length < 2) return;

    final List<(Appointment, Map<int, List<(DateTime, DateTime)>>)> byDateList =
        [];

    for (final j in jadwal) {
      final occs = _generateOccurrences(
        j.startTime,
        j.endTime,
        j.recurrenceRule,
        maxUnlimited: 26,
      );
      final Map<int, List<(DateTime, DateTime)>> mapByDate = {};
      for (final occ in occs) {
        mapByDate.putIfAbsent(_dateKey(occ.$1), () => []).add(occ);
      }
      byDateList.add((j, mapByDate));
    }

    for (int i = 0; i < byDateList.length; i++) {
      final (a, mapA) = byDateList[i];
      final keyA = a.id ?? a.subject;

      for (int k = i + 1; k < byDateList.length; k++) {
        final (b, mapB) = byDateList[k];
        final keyB = b.id ?? b.subject;

        final aStartMin = a.startTime.hour * 60 + a.startTime.minute;
        final aEndMin = a.endTime.hour * 60 + a.endTime.minute;
        final bStartMin = b.startTime.hour * 60 + b.startTime.minute;
        final bEndMin = b.endTime.hour * 60 + b.endTime.minute;
        if (!(aStartMin < bEndMin && aEndMin > bStartMin)) continue;

        final smaller = mapA.length <= mapB.length ? mapA : mapB;
        final larger = mapA.length <= mapB.length ? mapB : mapA;

        for (final dateKey in smaller.keys) {
          if (!larger.containsKey(dateKey)) continue;
          final listA = mapA[dateKey]!;
          final listB = mapB[dateKey]!;

          for (final (sA, eA) in listA) {
            for (final (sB, eB) in listB) {
              if (sA.isBefore(eB) && eA.isAfter(sB)) {
                _conflictingSlotKeys.add(_makeSlotKey(keyA, sA));
                _conflictingSlotKeys.add(_makeSlotKey(a.subject, sA));
                _conflictingSlotKeys.add(_makeSlotKey(keyB, sB));
                _conflictingSlotKeys.add(_makeSlotKey(b.subject, sB));
              }
            }
          }
        }
      }
    }
  }

  bool isSlotBentrokCepat(Appointment rendered) {
    if (_conflictingSlotKeys.isEmpty) return false;
    final keyId = rendered.recurrenceId ?? rendered.id ?? rendered.subject;
    return _conflictingSlotKeys.contains(
          _makeSlotKey(keyId, rendered.startTime),
        ) ||
        _conflictingSlotKeys.contains(
          _makeSlotKey(rendered.subject, rendered.startTime),
        );
  }

  List<(DateTime, DateTime)> _generateOccurrences(
    DateTime start,
    DateTime end,
    String? rule, {
    int maxUnlimited = 52,
  }) {
    final duration = end.difference(start);
    if (rule == null || rule.isEmpty) {
      return [(start, end)];
    }

    String freq = 'NONE';
    if (rule.contains('FREQ=DAILY')) {
      freq = 'DAILY';
    } else if (rule.contains('FREQ=WEEKLY')) {
      freq = 'WEEKLY';
    } else if (rule.contains('FREQ=MONTHLY')) {
      freq = 'MONTHLY';
    } else {
      return [(start, end)];
    }

    final countMatch = RegExp(r'COUNT=(\d+)').firstMatch(rule);
    final limit = countMatch != null
        ? (int.tryParse(countMatch.group(1)!) ?? 1).clamp(1, 365)
        : (freq == 'DAILY' ? 90 : maxUnlimited);

    final result = <(DateTime, DateTime)>[];
    for (int i = 0; i < limit; i++) {
      DateTime occStart;
      if (freq == 'DAILY') {
        occStart = DateTime(
          start.year,
          start.month,
          start.day + i,
          start.hour,
          start.minute,
        );
      } else if (freq == 'WEEKLY') {
        occStart = DateTime(
          start.year,
          start.month,
          start.day + (i * 7),
          start.hour,
          start.minute,
        );
      } else {
        occStart = DateTime(
          start.year,
          start.month + i,
          start.day,
          start.hour,
          start.minute,
        );
      }
      result.add((occStart, occStart.add(duration)));
    }
    return result;
  }

  bool _jadwalHadirPadaSlot(
    Appointment j,
    DateTime slotStart,
    DateTime slotEnd,
  ) {
    final rule = j.recurrenceRule ?? '';

    if (rule.isEmpty) {
      return slotStart.isBefore(j.endTime) && slotEnd.isAfter(j.startTime);
    }

    final slotDate = DateTime(slotStart.year, slotStart.month, slotStart.day);
    final jDate = DateTime(
      j.startTime.year,
      j.startTime.month,
      j.startTime.day,
    );
    if (slotDate.isBefore(jDate)) return false;

    int? occIndex;
    if (rule.contains('FREQ=DAILY')) {
      occIndex = slotDate.difference(jDate).inDays;
    } else if (rule.contains('FREQ=WEEKLY')) {
      final diffDays = slotDate.difference(jDate).inDays;
      if (diffDays % 7 != 0) return false;
      occIndex = diffDays ~/ 7;
    } else if (rule.contains('FREQ=MONTHLY')) {
      if (slotDate.day != jDate.day) return false;
      occIndex =
          (slotDate.year - jDate.year) * 12 + (slotDate.month - jDate.month);
    }

    if (occIndex == null || occIndex < 0) return false;

    final countMatch = RegExp(r'COUNT=(\d+)').firstMatch(rule);
    if (countMatch != null) {
      final maxCount = int.tryParse(countMatch.group(1)!) ?? 0;
      if (maxCount > 0 && occIndex >= maxCount) return false;
    }

    final duration = j.endTime.difference(j.startTime);
    final jOccStart = DateTime(
      slotDate.year,
      slotDate.month,
      slotDate.day,
      j.startTime.hour,
      j.startTime.minute,
    );
    final jOccEnd = jOccStart.add(duration);

    return slotStart.isBefore(jOccEnd) && slotEnd.isAfter(jOccStart);
  }

  List<ConflictDetail> cariJadwalBentrok(
    DateTime mulai,
    DateTime selesai, {
    Appointment? kecuali,
    String? recurrenceRuleBaru,
  }) {
    final masterKecuali = kecuali != null
        ? findMasterAppointment(kecuali)
        : null;

    final candidateOccs = _generateOccurrences(
      mulai,
      selesai,
      recurrenceRuleBaru,
    );

    final conflicts = <ConflictDetail>[];

    for (final existing in jadwal) {
      if (masterKecuali != null &&
          (identical(existing, masterKecuali) ||
              (existing.id != null && existing.id == masterKecuali.id))) {
        continue;
      }

      final matchedDates = <DateTime>[];
      for (final (cStart, cEnd) in candidateOccs) {
        if (_jadwalHadirPadaSlot(existing, cStart, cEnd)) {
          matchedDates.add(cStart);
        }
      }

      if (matchedDates.isNotEmpty) {
        conflicts.add(
          ConflictDetail(
            existingAppointment: existing,
            conflictDates: matchedDates,
          ),
        );
      }
    }

    return conflicts;
  }

  List<Appointment> getBentrokPadaSlot(Appointment rendered) {
    final master = findMasterAppointment(rendered);
    return jadwal.where((other) {
      if (identical(other, master) ||
          (other.id != null && other.id == master.id)) {
        return false;
      }
      return _jadwalHadirPadaSlot(other, rendered.startTime, rendered.endTime);
    }).toList();
  }

  // CRUD JADWAL KE BACKEND NESTJS
  Future<bool> tambahAtauEditJadwal(
    Appointment baru, {
    Appointment? lama,
  }) async {
    try {
      final payloadModel = _appointmentToModel(baru);
      late final Appointment savedAppt;

      if (lama != null) {
        final master = findMasterAppointment(lama);
        final id = master.id?.toString() ?? '';
        final updated = await _repository.updateSchedule(id, payloadModel);
        savedAppt = _modelToAppointment(updated);

        final index = jadwal.indexWhere((j) => j.id == master.id);
        if (index != -1) {
          jadwal[index] = savedAppt;
        } else {
          jadwal.add(savedAppt);
        }
      } else {
        final created = await _repository.createSchedule(payloadModel);
        savedAppt = _modelToAppointment(created);
        jadwal.add(savedAppt);
      }

      // Jika filter tag sedang di kategori lain, kembalikan ke 'Semua' agar jadwal baru langsung tampak
      final savedCategory = savedAppt.notes ?? 'Lainnya';
      if (selectedCategoryFilter.value != 'Semua' &&
          selectedCategoryFilter.value != savedCategory) {
        selectedCategoryFilter.value = 'Semua';
      }

      isOfflineCache.value = false;
      _perbaruiCacheBentrok();
      _perbaruiDataSource();
      jadwal.refresh();
      await simpanKeLokal();
      return true;
    } catch (e) {
      Get.snackbar(
        'Gagal Menyimpan Jadwal',
        ApiClient.extractErrorMessage(e),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  Future<bool> hapusJadwal(Appointment hapus) async {
    try {
      final master = findMasterAppointment(hapus);
      final id = master.id?.toString() ?? '';
      await _repository.deleteSchedule(id);

      jadwal.removeWhere((j) => j.id == master.id);
      _perbaruiCacheBentrok();
      _perbaruiDataSource();
      jadwal.refresh();
      await simpanKeLokal();
      return true;
    } catch (e) {
      Get.snackbar(
        'Gagal Menghapus Jadwal',
        ApiClient.extractErrorMessage(e),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }
}
