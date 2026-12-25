class QuoteModel {
  final String text;
  final String author;

  QuoteModel({
    required this.text,
    required this.author,
  });

  factory QuoteModel.fromJson(Map<String, dynamic> json) {
    return QuoteModel(
      text: json['quote'] ?? json['q'] ?? '',
      author: json['author'] ?? json['a'] ?? 'Anonim',
    );
  }
}

class WellnessLogModel {
  final String? id;
  final String logDate; // Format API & DB: "YYYY-MM-DD"
  final String mood;
  final int waterGlasses;
  final double sleepHours;
  final bool sleepReminderActive;
  final bool hadBreakfast;
  final bool hadLunch;
  final bool hadDinner;
  final int mealsCount;
  final int score;
  final String note;

  WellnessLogModel({
    this.id,
    required this.logDate,
    required this.mood,
    required this.waterGlasses,
    required this.sleepHours,
    this.sleepReminderActive = true,
    this.hadBreakfast = false,
    this.hadLunch = false,
    this.hadDinner = false,
    required this.mealsCount,
    required this.score,
    required this.note,
  });

  /// Format tampilan ramah pengguna: "DD/MM/YYYY"
  String get displayDate {
    final parts = logDate.split('-');
    if (parts.length == 3) {
      return '${parts[2]}/${parts[1]}/${parts[0]}';
    }
    return logDate;
  }

  /// Payload ketat sesuai UpsertWellnessLogDto di NestJS
  Map<String, dynamic> toApiPayload() {
    const validMoods = ['Semangat', 'Senang', 'Biasa', 'Lelah', 'Stres'];
    final safeMood = validMoods.contains(mood) ? mood : 'Biasa';

    return {
      'logDate': logDate,
      'mood': safeMood,
      'waterGlasses': waterGlasses.clamp(0, 16),
      'sleepHours': double.parse(sleepHours.clamp(0.0, 24.0).toStringAsFixed(1)),
      'sleepReminderActive': sleepReminderActive,
      'hadBreakfast': hadBreakfast,
      'hadLunch': hadLunch,
      'hadDinner': hadDinner,
      'note': note.trim(),
    };
  }

  /// Format cache lokal (SharedPreferences)
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'logDate': logDate,
      'mood': mood,
      'waterGlasses': waterGlasses,
      'sleepHours': sleepHours,
      'sleepReminderActive': sleepReminderActive,
      'hadBreakfast': hadBreakfast,
      'hadLunch': hadLunch,
      'hadDinner': hadDinner,
      'mealsCount': mealsCount,
      'score': score,
      'note': note,
    };
  }

  factory WellnessLogModel.fromMap(Map<String, dynamic> map) {
    final rawDate = (map['logDate'] ?? map['date'] ?? '').toString();
    final normalizedDate = _normalizeDate(rawDate);
    final breakfast = map['hadBreakfast'] == true;
    final lunch = map['hadLunch'] == true;
    final dinner = map['hadDinner'] == true;
    final computedMeals =
        (breakfast ? 1 : 0) + (lunch ? 1 : 0) + (dinner ? 1 : 0);

    return WellnessLogModel(
      id: map['id']?.toString(),
      logDate: normalizedDate,
      mood: (map['mood'] ?? 'Biasa').toString(),
      waterGlasses: (map['waterGlasses'] as num?)?.toInt() ?? 0,
      sleepHours: (map['sleepHours'] as num?)?.toDouble() ?? 7.0,
      sleepReminderActive: map['sleepReminderActive'] is bool
          ? map['sleepReminderActive'] as bool
          : true,
      hadBreakfast: breakfast,
      hadLunch: lunch,
      hadDinner: dinner,
      mealsCount: (map['mealsCount'] as num?)?.toInt() ?? computedMeals,
      score: (map['score'] as num?)?.toInt() ?? 0,
      note: (map['note'] ?? '').toString(),
    );
  }

  static String _normalizeDate(String raw) {
    // Konversi jika ada data cache lama berformat "DD/MM/YYYY"
    if (raw.contains('/')) {
      final parts = raw.split('/');
      if (parts.length == 3) {
        return '${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}';
      }
    }
    return raw;
  }
}