import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';
import 'package:unilife/core/route/app_routes.dart';
import 'package:unilife/features/auth/presentation/controllers/auth_controller.dart';
import 'package:unilife/features/home/presentation/controllers/home_controller.dart';
import 'package:unilife/features/home/presentation/widgets/main_bottom_nav.dart';
import 'package:unilife/features/materials/presentation/controllers/materials_controller.dart';
import 'package:unilife/features/materials/presentation/pages/camera_page.dart';
import 'package:unilife/features/materials/presentation/pages/materials_page.dart';
import 'package:unilife/features/schedule/presentation/controllers/schedule_controller.dart';
import 'package:unilife/features/schedule/presentation/pages/schedule_page.dart';
import 'package:unilife/features/wellness/presentation/controllers/wellness_controller.dart';
import 'package:unilife/features/wellness/presentation/pages/wellness_page.dart';

class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final index = controller.currentIndex.value;

      Widget page;
      switch (index) {
        case 1:
          page = const SchedulePage();
          break;
        case 2:
          page = const MaterialsPage();
          break;
        case 3:
          page = const WellnessPage();
          break;
        default:
          page = DashboardContent(onNavigate: controller.changePage);
      }

      return Scaffold(
        appBar: index == 0 ? _buildDashboardAppBar(context) : null,
        body: page,
        bottomNavigationBar: const MainBottomNav(),
      );
    });
  }

  PreferredSizeWidget _buildDashboardAppBar(BuildContext context) {
    final authController = Get.find<AuthController>();

    return AppBar(
      titleSpacing: 16,
      title: const Row(
        children: [
          Icon(Icons.school_rounded, color: Colors.blueAccent, size: 24),
          SizedBox(width: 8),
          Text(
            'UniLife',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Obx(() {
            final name = authController.currentUser.value?.name ?? 'M';
            final initial = name.trim().isNotEmpty
                ? name.trim()[0].toUpperCase()
                : 'M';

            return InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => _showAccountSheet(context),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: CircleAvatar(
                  radius: 17,
                  backgroundColor: Colors.blueAccent.withValues(alpha: 0.2),
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.blueAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  void _showAccountSheet(BuildContext context) {
    final authController = Get.find<AuthController>();
    final user = authController.currentUser.value;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.blueAccent.withValues(alpha: 0.2),
                  child: Text(
                    (user?.name.isNotEmpty == true)
                        ? user!.name[0].toUpperCase()
                        : 'M',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueAccent,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name ?? 'Mahasiswa',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user?.email ?? '-',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.white60,
                        ),
                      ),
                      if (user?.nim != null && user!.nim!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          'NIM: ${user.nim}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.blueAccent,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(color: Colors.white12),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                  side: const BorderSide(color: Colors.redAccent),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(sheetCtx);
                  authController.logout();
                },
                icon: const Icon(Icons.logout_rounded, size: 18),
                label: const Text(
                  'Keluar Akun',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardContent extends StatelessWidget {
  final void Function(int) onNavigate;

  const DashboardContent({super.key, required this.onNavigate});

  static const _days = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const _months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  String _timeGreeting(int hour) {
    if (hour < 11) return 'Selamat Pagi';
    if (hour < 15) return 'Selamat Siang';
    if (hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  /// Menyaring jadwal hari ini termasuk jadwal berulang (DAILY/WEEKLY/MONTHLY)
  List<Appointment> _getTodaySchedules(
    List<Appointment> allSchedules,
    DateTime now,
  ) {
    final today = DateTime(now.year, now.month, now.day);
    final result = <Appointment>[];

    for (final item in allSchedules) {
      final itemDate = DateTime(
        item.startTime.year,
        item.startTime.month,
        item.startTime.day,
      );
      final rule = item.recurrenceRule ?? '';

      if (rule.isEmpty) {
        if (itemDate == today) result.add(item);
        continue;
      }

      if (today.isBefore(itemDate)) continue;

      int? occIndex;
      if (rule.contains('FREQ=DAILY')) {
        occIndex = today.difference(itemDate).inDays;
      } else if (rule.contains('FREQ=WEEKLY')) {
        final diffDays = today.difference(itemDate).inDays;
        if (diffDays % 7 != 0) continue;
        occIndex = diffDays ~/ 7;
      } else if (rule.contains('FREQ=MONTHLY')) {
        if (today.day != itemDate.day) continue;
        occIndex =
            (today.year - itemDate.year) * 12 + (today.month - itemDate.month);
      }

      if (occIndex == null || occIndex < 0) continue;

      final countMatch = RegExp(r'COUNT=(\d+)').firstMatch(rule);
      if (countMatch != null) {
        final maxCount = int.tryParse(countMatch.group(1)!) ?? 0;
        if (maxCount > 0 && occIndex >= maxCount) continue;
      }

      final duration = item.endTime.difference(item.startTime);
      final todayStart = DateTime(
        today.year,
        today.month,
        today.day,
        item.startTime.hour,
        item.startTime.minute,
      );

      result.add(
        Appointment(
          id: item.id,
          startTime: todayStart,
          endTime: todayStart.add(duration),
          subject: item.subject,
          location: item.location,
          notes: item.notes,
          color: item.color,
          recurrenceRule: item.recurrenceRule,
        ),
      );
    }

    result.sort((a, b) => a.startTime.compareTo(b.startTime));
    return result;
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _countdownLabel(DateTime target, DateTime now) {
    final diff = target.difference(now);
    if (diff.inMinutes <= 0) return 'Segera dimulai';
    if (diff.inHours >= 1) {
      final mins = diff.inMinutes % 60;
      return mins > 0
          ? 'Mulai dalam ${diff.inHours} jam $mins mnt'
          : 'Mulai dalam ${diff.inHours} jam';
    }
    return 'Mulai dalam ${diff.inMinutes} menit';
  }

  Future<void> _quickScanMateri(MaterialsController materialsController) async {
    final savedPath = await Get.to<String>(() => const CameraPage());
    if (savedPath != null) {
      final uploaded = await materialsController.uploadScannedFile(savedPath);
      if (uploaded != null) {
        Get.snackbar(
          'Scan Berhasil',
          'Foto materi diunggah ke server. Atur foldernya di tab Materi.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final scheduleController = Get.find<ScheduleController>();
    final materialsController = Get.find<MaterialsController>();
    final wellnessController = Get.find<WellnessController>();
    final now = DateTime.now();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. HEADER SAPAAN PERSONAL & TANGGAL
          Obx(() {
            final fullName = authController.currentUser.value?.name.trim();
            final firstName = (fullName != null && fullName.isNotEmpty)
                ? fullName.split(' ').first
                : 'Mahasiswa';

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_timeGreeting(now.hour)}, $firstName',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_days[now.weekday - 1]}, ${now.day} ${_months[now.month - 1]} ${now.year}',
                  style: const TextStyle(fontSize: 13, color: Colors.white60),
                ),
              ],
            );
          }),

          const SizedBox(height: 18),

          // 2. HERO CARD: FOKUS SAAT INI / JADWAL BERIKUTNYA
          Obx(() {
            final todaySchedules = _getTodaySchedules(
              scheduleController.jadwal.toList(),
              now,
            );
            return _buildFocusHeroCard(
              todaySchedules: todaySchedules,
              now: now,
              scheduleController: scheduleController,
            );
          }),

          const SizedBox(height: 22),

          // 3. AGENDA HARI INI (TIMELINE RINGKAS)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Agenda Hari Ini',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () => onNavigate(1),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                child: const Text('Buka Kalender'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Obx(() {
            if (scheduleController.isLoading.value) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final todaySchedules = _getTodaySchedules(
              scheduleController.jadwal.toList(),
              now,
            );

            if (todaySchedules.isEmpty) {
              return _buildEmptyAgendaCard();
            }

            return Column(
              children: todaySchedules.map((item) {
                return _buildAgendaItem(
                  item: item,
                  now: now,
                  scheduleController: scheduleController,
                );
              }).toList(),
            );
          }),

          const SizedBox(height: 22),

          // 4. RINGKASAN KESEHATAN HARIAN (INTERAKTIF & DATA NYATA)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Kesehatan Hari Ini',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () => onNavigate(3),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                child: const Text('Detail'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Obx(() => _buildWellnessCard(wellnessController)),

          const SizedBox(height: 22),

          // 5. MATERI KULIAH & PINTASAN AKSI LANGSUNG
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Materi & Pintasan',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () => onNavigate(2),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                child: const Text('Lihat Semua'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Obx(() => _buildMaterialsSummaryCard(materialsController)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildActionShortcut(
                  icon: Icons.document_scanner_rounded,
                  title: 'Scan Materi',
                  subtitle: 'Foto catatan langsung',
                  color: Colors.blueAccent,
                  onTap: () => _quickScanMateri(materialsController),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildActionShortcut(
                  icon: Icons.map_rounded,
                  title: 'Peta Kampus',
                  subtitle: 'Cari gedung & ruang',
                  color: Colors.tealAccent,
                  onTap: () => Get.toNamed(Routes.MAP),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // 6. KUTIPAN MOTIVASI HARIAN (RINGKAS)
          Obx(() => _buildQuoteCard(wellnessController)),
        ],
      ),
    );
  }

  Widget _buildFocusHeroCard({
    required List<Appointment> todaySchedules,
    required DateTime now,
    required ScheduleController scheduleController,
  }) {
    Appointment? ongoing;
    Appointment? upcoming;

    for (final item in todaySchedules) {
      if (now.isAfter(item.startTime) && now.isBefore(item.endTime)) {
        ongoing = item;
        break;
      }
      if (upcoming == null && item.startTime.isAfter(now)) {
        upcoming = item;
      }
    }

    final focusItem = ongoing ?? upcoming;
    final isOngoing = ongoing != null;

    if (focusItem == null) {
      final hasFinishedToday = todaySchedules.isNotEmpty;
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1F2B4D), Color(0xFF1B1F2E)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.greenAccent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.check_circle_outline_rounded,
                color: Colors.greenAccent,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasFinishedToday
                        ? 'Semua jadwal hari ini selesai!'
                        : 'Hari ini bebas jadwal',
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    hasFinishedToday
                        ? '${todaySchedules.length} kegiatan telah tuntas. Jangan lupa istirahat & check-in wellness.'
                        : 'Gunakan waktu luangmu untuk merapikan materi atau istirahat cukup.',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final category = focusItem.notes ?? 'Kuliah';
    final catColor = scheduleController.getCategoryColor(category);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [catColor.withValues(alpha: 0.38), const Color(0xFF1E2230)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: catColor.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isOngoing
                      ? Colors.greenAccent.withValues(alpha: 0.2)
                      : Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isOngoing
                      ? 'Sedang Berlangsung'
                      : _countdownLabel(focusItem.startTime, now),
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: isOngoing ? Colors.greenAccent : Colors.white,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                category,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white70,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            focusItem.subject,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.access_time_rounded,
                size: 16,
                color: Colors.white70,
              ),
              const SizedBox(width: 6),
              Text(
                '${_formatTime(focusItem.startTime)} - ${_formatTime(focusItem.endTime)}',
                style: const TextStyle(fontSize: 13, color: Colors.white),
              ),
              const SizedBox(width: 14),
              const Icon(
                Icons.location_on_outlined,
                size: 16,
                color: Colors.white70,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  (focusItem.location?.isNotEmpty == true)
                      ? focusItem.location!
                      : 'Lokasi belum diisi',
                  style: const TextStyle(fontSize: 13, color: Colors.white70),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white24),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => onNavigate(1),
                  icon: const Icon(Icons.calendar_month_outlined, size: 16),
                  label: const Text(
                    'Lihat Jadwal',
                    style: TextStyle(fontSize: 12.5),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => Get.toNamed(Routes.MAP),
                  icon: const Icon(Icons.map_outlined, size: 16),
                  label: const Text(
                    'Peta Lokasi',
                    style: TextStyle(fontSize: 12.5),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAgendaItem({
    required Appointment item,
    required DateTime now,
    required ScheduleController scheduleController,
  }) {
    final category = item.notes ?? 'Lainnya';
    final color = scheduleController.getCategoryColor(category);
    final isDone = now.isAfter(item.endTime);
    final isNow = now.isAfter(item.startTime) && now.isBefore(item.endTime);

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => onNavigate(1),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isNow ? color.withValues(alpha: 0.8) : Colors.white10,
          ),
        ),
        child: Row(
          children: [
            // Kolom Waktu
            SizedBox(
              width: 52,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _formatTime(item.startTime),
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: isDone ? Colors.white38 : Colors.white,
                    ),
                  ),
                  Text(
                    _formatTime(item.endTime),
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Colors.white54,
                    ),
                  ),
                ],
              ),
            ),
            // Garis Warna Kategori
            Container(
              width: 4,
              height: 40,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: isDone ? Colors.white24 : color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            // Detail Kegiatan
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.subject,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.bold,
                      color: isDone ? Colors.white54 : Colors.white,
                      decoration: isDone ? TextDecoration.lineThrough : null,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${(item.location?.isNotEmpty == true) ? item.location : "-"} • $category',
                    style: const TextStyle(fontSize: 12, color: Colors.white60),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (isNow)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.greenAccent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Aktif',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.greenAccent,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyAgendaCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.event_available_rounded,
            color: Colors.white54,
            size: 28,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Tidak ada jadwal kegiatan hari ini.',
              style: TextStyle(color: Colors.white60, fontSize: 13.5),
            ),
          ),
          TextButton(
            onPressed: () => onNavigate(1),
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }

  Widget _buildWellnessCard(WellnessController wellness) {
    final score = wellness.wellnessScore;
    final statusColor = wellness.burnoutColor;
    final mood = wellness.selectedMood.value;
    final water = wellness.waterGlasses.value;
    final targetWater = wellness.targetWaterGlasses;
    final sleep = wellness.sleepHours.value;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => onNavigate(3),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: statusColor.withValues(alpha: 0.35)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 54,
                      height: 54,
                      child: CircularProgressIndicator(
                        value: score / 100,
                        strokeWidth: 5.5,
                        backgroundColor: Colors.white12,
                        valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                      ),
                    ),
                    Text(
                      '$score%',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        wellness.burnoutStatus,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Mood: ${mood.isEmpty ? "Belum diisi" : mood} • Tidur: ${sleep.toStringAsFixed(1)} jam',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(color: Colors.white10, height: 1),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.water_drop_rounded,
                  size: 18,
                  color: Colors.lightBlueAccent,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Hidrasi: $water / $targetWater gelas',
                    style: const TextStyle(fontSize: 13, color: Colors.white),
                  ),
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.lightBlueAccent.withValues(
                      alpha: 0.14,
                    ),
                    foregroundColor: Colors.lightBlueAccent,
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: wellness.addWater,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('1 Gelas', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMaterialsSummaryCard(MaterialsController materials) {
    final folderCount = materials.savedFolders.length;
    final totalFiles = materials.savedPhotos.length;
    final unorganized = materials.unorganizedFiles.length;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => onNavigate(2),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white10),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.folder_rounded,
                color: Colors.amber,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$folderCount Folder • $totalFiles File Materi',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    unorganized > 0
                        ? '$unorganized file belum dimasukkan ke folder'
                        : 'Semua materi tersimpan rapi di folder',
                    style: TextStyle(
                      fontSize: 12,
                      color: unorganized > 0
                          ? Colors.amberAccent
                          : Colors.white60,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white54),
          ],
        ),
      ),
    );
  }

  Widget _buildActionShortcut({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white10),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11, color: Colors.white54),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuoteCard(WellnessController wellness) {
    final quote = wellness.currentQuote.value;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D28),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.indigoAccent.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.format_quote_rounded,
            color: Colors.indigoAccent,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '"${quote.text}"',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontStyle: FontStyle.italic,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '— ${quote.author}',
                  style: const TextStyle(fontSize: 11, color: Colors.white54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
