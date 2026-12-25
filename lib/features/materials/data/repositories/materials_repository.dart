import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_config.dart';
import '../models/material_model.dart';

class MaterialsRepository {
  final ApiClient _apiClient;

  MaterialsRepository(this._apiClient);

  // --- FOLDERS ---
  Future<List<MaterialFolderModel>> getFolders() async {
    final response = await _apiClient.dio.get('/materials/folders');
    final list = response.data as List;
    return list
        .map(
          (item) =>
              MaterialFolderModel.fromMap(Map<String, dynamic>.from(item)),
        )
        .toList();
  }

  Future<MaterialFolderModel> createFolder(String name) async {
    final response = await _apiClient.dio.post(
      '/materials/folders',
      data: {'name': name.trim()},
    );
    return MaterialFolderModel.fromMap(Map<String, dynamic>.from(response.data));
  }

  Future<void> deleteFolder(String folderId) async {
    await _apiClient.dio.delete('/materials/folders/$folderId');
  }

  // --- MATERIALS ---
  Future<List<MaterialModel>> getMaterials({String? folderId}) async {
    final response = await _apiClient.dio.get(
      '/materials',
      queryParameters: folderId != null ? {'folderId': folderId} : null,
    );
    final list = response.data as List;
    return list
        .map((item) => MaterialModel.fromMap(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<MaterialModel> uploadFile({
    required File file,
    String? fileName,
    String? folderId,
  }) async {
    final uploadName = fileName ?? p.basename(file.path);
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        filename: uploadName,
      ),
      if (folderId != null && folderId.isNotEmpty) 'folderId': folderId,
    });

    final response = await _apiClient.dio.post(
      '/materials/upload',
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );

    return MaterialModel.fromMap(Map<String, dynamic>.from(response.data));
  }

  Future<MaterialModel> updateMaterial({
    required String id,
    String? fileName,
    bool updateFolder = false,
    String? folderId,
  }) async {
    final payload = <String, dynamic>{
      if (fileName != null) 'fileName': fileName.trim(),
      if (updateFolder) 'folderId': folderId,
    };

    final response = await _apiClient.dio.patch(
      '/materials/$id',
      data: payload,
    );
    return MaterialModel.fromMap(Map<String, dynamic>.from(response.data));
  }

  Future<void> deleteMaterial(String id) async {
    await _apiClient.dio.delete('/materials/$id');
  }

  /// Unduh file dari server ke folder cache sementara agar bisa dibuka dengan OpenFilex
  Future<File> downloadToCache(MaterialModel material) async {
    final tempDir = await getTemporaryDirectory();
    final cacheDir = Directory(p.join(tempDir.path, 'unilife_materials_cache'));
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }

    final safeName = material.fileName.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    final localPath = p.join(cacheDir.path, '${material.id}_$safeName');
    final localFile = File(localPath);

    if (await localFile.exists()) {
      return localFile;
    }

    final url = ApiConfig.resolveFileUrl(material.fileUrl);
    await _apiClient.dio.download(url, localPath);
    return localFile;
  }
}