import '../../../../core/network/api_client.dart';
import '../models/schedule_model.dart';

class ScheduleRepository {
  final ApiClient _apiClient;

  ScheduleRepository(this._apiClient);

  Future<List<ScheduleModel>> getSchedules({String? category}) async {
    final response = await _apiClient.dio.get(
      '/schedules',
      queryParameters: (category != null && category != 'Semua')
          ? {'category': category}
          : null,
    );

    final list = response.data as List;
    return list
        .map((item) => ScheduleModel.fromMap(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<ScheduleModel> createSchedule(ScheduleModel schedule) async {
    final response = await _apiClient.dio.post(
      '/schedules',
      data: schedule.toApiPayload(),
    );
    return ScheduleModel.fromMap(Map<String, dynamic>.from(response.data));
  }

  Future<ScheduleModel> updateSchedule(String id, ScheduleModel schedule) async {
    final response = await _apiClient.dio.patch(
      '/schedules/$id',
      data: schedule.toApiPayload(),
    );
    return ScheduleModel.fromMap(Map<String, dynamic>.from(response.data));
  }

  Future<void> deleteSchedule(String id) async {
    await _apiClient.dio.delete('/schedules/$id');
  }

  Future<List<CustomTagModel>> getCustomTags() async {
    final response = await _apiClient.dio.get('/schedules/tags');
    final list = response.data as List;
    return list
        .map((item) => CustomTagModel.fromMap(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<CustomTagModel> createCustomTag({
    required String name,
    required String colorHex,
  }) async {
    final response = await _apiClient.dio.post(
      '/schedules/tags',
      data: {
        'name': name.trim(),
        'colorHex': colorHex.toUpperCase(),
      },
    );
    return CustomTagModel.fromMap(Map<String, dynamic>.from(response.data));
  }

  Future<void> deleteCustomTag(String id) async {
    await _apiClient.dio.delete('/schedules/tags/$id');
  }
}