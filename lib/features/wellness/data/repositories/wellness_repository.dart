import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../models/quote_model.dart';

class WellnessRepository {
  final ApiClient _apiClient;

  WellnessRepository(this._apiClient);

  Future<List<WellnessLogModel>> getLogs({int limit = 30}) async {
    final response = await _apiClient.dio.get(
      '/wellness/logs',
      queryParameters: {'limit': limit},
    );

    final list = response.data as List;
    return list
        .map(
          (item) => WellnessLogModel.fromMap(Map<String, dynamic>.from(item)),
        )
        .toList();
  }

  Future<WellnessLogModel?> getLogByDate(String logDate) async {
    try {
      final response = await _apiClient.dio.get('/wellness/logs/$logDate');
      return WellnessLogModel.fromMap(Map<String, dynamic>.from(response.data));
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<WellnessLogModel> upsertLog(WellnessLogModel log) async {
    final response = await _apiClient.dio.put(
      '/wellness/logs',
      data: log.toApiPayload(),
    );
    return WellnessLogModel.fromMap(Map<String, dynamic>.from(response.data));
  }

  Future<void> deleteLogByDate(String logDate) async {
    await _apiClient.dio.delete('/wellness/logs/$logDate');
  }
}
