import 'dart:convert';
import 'package:flutter/material.dart';

class ScheduleModel {
  final String id;
  final String subject;
  final String location;
  final String category;
  final DateTime startTime;
  final DateTime endTime;
  final String? recurrenceRule;

  ScheduleModel({
    required this.id,
    required this.subject,
    required this.location,
    required this.category,
    required this.startTime,
    required this.endTime,
    this.recurrenceRule,
  });

  ScheduleModel copyWith({
    String? id,
    String? subject,
    String? location,
    String? category,
    DateTime? startTime,
    DateTime? endTime,
    String? recurrenceRule,
  }) {
    return ScheduleModel(
      id: id ?? this.id,
      subject: subject ?? this.subject,
      location: location ?? this.location,
      category: category ?? this.category,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      recurrenceRule: recurrenceRule ?? this.recurrenceRule,
    );
  }

  /// Payload untuk POST /api/schedules dan PATCH /api/schedules/:id
  Map<String, dynamic> toApiPayload() {
    return {
      'subject': subject.trim(),
      'location': location.trim(),
      'category': category.trim().isEmpty ? 'Lainnya' : category.trim(),
      'startTime': startTime.toUtc().toIso8601String(),
      'endTime': endTime.toUtc().toIso8601String(),
      'recurrenceRule':
          (recurrenceRule == null || recurrenceRule!.trim().isEmpty)
              ? null
              : recurrenceRule!.trim(),
    };
  }

  /// Format simpan cache lokal (SharedPreferences)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'subject': subject,
      'location': location,
      'category': category,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'recurrenceRule': recurrenceRule,
    };
  }

  /// Parsing respons dari NestJS (UTC -> Local) maupun cache lama
  factory ScheduleModel.fromMap(Map<String, dynamic> map) {
    final rawStart = (map['startTime'] ?? map['mulai']).toString();
    final rawEnd = (map['endTime'] ?? map['selesai']).toString();

    return ScheduleModel(
      id: map['id']?.toString() ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      subject: (map['subject'] ?? map['nama'] ?? '').toString(),
      location: (map['location'] ?? map['lokasi'] ?? '').toString(),
      category: (map['category'] ?? map['kategori'] ?? 'Lainnya').toString(),
      startTime: DateTime.parse(rawStart).toLocal(),
      endTime: DateTime.parse(rawEnd).toLocal(),
      recurrenceRule: map['recurrenceRule']?.toString(),
    );
  }

  String toJson() => json.encode(toMap());

  factory ScheduleModel.fromJson(String source) =>
      ScheduleModel.fromMap(json.decode(source));
}

class CustomTagModel {
  final String id;
  final String name;
  final String colorHex;

  CustomTagModel({
    required this.id,
    required this.name,
    required this.colorHex,
  });

  int get colorValue => hexToColorInt(colorHex);

  factory CustomTagModel.fromMap(Map<String, dynamic> map) {
    return CustomTagModel(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      colorHex: map['colorHex']?.toString() ?? '#FFFF4081',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'colorHex': colorHex,
    };
  }

  static String colorToHex(Color color) {
    final hex = color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();
    return '#$hex';
  }

  static int hexToColorInt(String hex) {
    var clean = hex.trim().replaceFirst('#', '');
    if (clean.length == 6) {
      clean = 'FF$clean';
    }
    return int.tryParse(clean, radix: 16) ?? Colors.pinkAccent.toARGB32();
  }
}