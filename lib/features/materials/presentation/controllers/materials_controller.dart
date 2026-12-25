import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/token_storage.dart';
import '../../data/models/material_model.dart';
import '../../data/repositories/materials_repository.dart';

class MaterialsController extends GetxController {
  final MaterialsRepository _repository = Get.find<MaterialsRepository>();
  final TokenStorage _tokenStorage = Get.find<TokenStorage>();

  static const _cacheFoldersKey = 'materials_folders_v2';
  static const _cacheFilesKey = 'materials_files_v2';

  var savedFolders = <MaterialFolderModel>[].obs;
  var allMaterials = <MaterialModel>[].obs;
  var unorganizedFiles = <MaterialModel>[].obs;
  var currentFolderFiles = <MaterialModel>[].obs;

  var isLoading = false.obs;
  var isUploading = false.obs;
  var isOfflineCache = false.obs;

  /// Alias agar Dashboard HomePage tetap sinkron menghitung total file
  RxList<MaterialModel> get savedPhotos => allMaterials;

  @override
  void onInit() {
    super.onInit();
    loadSavedFoldersAndPhotos();
  }

  void _syncDerivedLists({String? activeFolderId}) {
    unorganizedFiles.value =
        allMaterials.where((m) => m.folderId == null || m.folderId!.isEmpty).toList();

    // Hitung ulang jumlah file per folder agar selalu akurat
    savedFolders.value = savedFolders.map((folder) {
      final count = allMaterials.where((m) => m.folderId == folder.id).length;
      return folder.copyWith(fileCount: count);
    }).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    if (activeFolderId != null) {
      currentFolderFiles.value =
          allMaterials.where((m) => m.folderId == activeFolderId).toList();
    }
  }

  Future<void> _saveCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _cacheFoldersKey,
        jsonEncode(savedFolders.map((f) => f.toMap()).toList()),
      );
      await prefs.setString(
        _cacheFilesKey,
        jsonEncode(allMaterials.map((m) => m.toMap()).toList()),
      );
    } catch (e) {
      debugPrint('Gagal menyimpan cache materi: $e');
    }
  }

  Future<void> _loadCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final foldersRaw = prefs.getString(_cacheFoldersKey);
      final filesRaw = prefs.getString(_cacheFilesKey);

      if (foldersRaw != null) {
        final list = jsonDecode(foldersRaw) as List;
        savedFolders.value = list
            .map(
              (e) => MaterialFolderModel.fromMap(Map<String, dynamic>.from(e)),
            )
            .toList();
      } else {
        savedFolders.clear();
      }

      if (filesRaw != null) {
        final list = jsonDecode(filesRaw) as List;
        allMaterials.value = list
            .map((e) => MaterialModel.fromMap(Map<String, dynamic>.from(e)))
            .toList();
      } else {
        allMaterials.clear();
      }

      _syncDerivedLists();
    } catch (e) {
      debugPrint('Gagal memuat cache materi: $e');
    }
  }

  Future<void> loadSavedFoldersAndPhotos({String? activeFolderId}) async {
    isLoading.value = true;
    try {
      if (await _tokenStorage.hasToken()) {
        final results = await Future.wait([
          _repository.getFolders(),
          _repository.getMaterials(),
        ]);

        savedFolders.value = results[0] as List<MaterialFolderModel>;
        allMaterials.value = results[1] as List<MaterialModel>;
        isOfflineCache.value = false;

        _syncDerivedLists(activeFolderId: activeFolderId);
        await _saveCache();
      } else {
        await _loadCache();
      }
    } catch (e) {
      debugPrint('Gagal memuat materi dari server, pakai cache: $e');
      isOfflineCache.value = true;
      await _loadCache();
    } finally {
      isLoading.value = false;
    }
  }

  void loadFilesInFolder(String folderId) {
    currentFolderFiles.value =
        allMaterials.where((m) => m.folderId == folderId).toList();
  }

  int getFileCountInFolder(String folderId) {
    return allMaterials.where((m) => m.folderId == folderId).length;
  }

  // --- CRUD FOLDER ---
  Future<bool> createNewFolder(String folderName) async {
    final cleanName = folderName.trim();
    if (cleanName.isEmpty) return false;

    try {
      final created = await _repository.createFolder(cleanName);
      savedFolders.add(created);
      _syncDerivedLists();
      await _saveCache();
      Get.snackbar(
        'Sukses',
        'Folder "${created.name}" berhasil dibuat.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Gagal Membuat Folder',
        ApiClient.extractErrorMessage(e),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  Future<bool> deleteFolder(MaterialFolderModel folder) async {
    try {
      await _repository.deleteFolder(folder.id);
      savedFolders.removeWhere((f) => f.id == folder.id);
      allMaterials.removeWhere((m) => m.folderId == folder.id);
      currentFolderFiles.clear();
      _syncDerivedLists();
      await _saveCache();
      Get.snackbar(
        'Terhapus',
        'Folder "${folder.name}" beserta isinya berhasil dihapus.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Gagal Menghapus Folder',
        ApiClient.extractErrorMessage(e),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  // --- UPLOAD FILE (FILE PICKER & KAMERA SCAN) ---
  Future<List<MaterialModel>> pickAndUploadFiles({String? targetFolderId}) async {
    final uploaded = <MaterialModel>[];
    try {
      final result = await FilePicker.pickFiles(type: FileType.any);
      if (result.isEmpty) return [];

      isUploading.value = true;
      for (final picked in result) {
        if (picked.path == null) continue;
        final created = await _repository.uploadFile(
          file: File(picked.path!),
          fileName: picked.name,
          folderId: targetFolderId,
        );
        allMaterials.insert(0, created);
        uploaded.add(created);
      }

      _syncDerivedLists(activeFolderId: targetFolderId);
      await _saveCache();
    } catch (e) {
      Get.snackbar(
        'Gagal Mengunggah File',
        ApiClient.extractErrorMessage(e),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isUploading.value = false;
    }
    return uploaded;
  }

  Future<MaterialModel?> uploadScannedFile(
    String localImagePath, {
    String? targetFolderId,
  }) async {
    isUploading.value = true;
    try {
      final file = File(localImagePath);
      final created = await _repository.uploadFile(
        file: file,
        fileName: p.basename(localImagePath),
        folderId: targetFolderId,
      );

      // Bersihkan file sementara lokal setelah berhasil diunggah ke server
      try {
        if (await file.exists()) await file.delete();
      } catch (_) {}

      allMaterials.insert(0, created);
      _syncDerivedLists(activeFolderId: targetFolderId);
      await _saveCache();
      return created;
    } catch (e) {
      Get.snackbar(
        'Gagal Mengunggah Scan',
        ApiClient.extractErrorMessage(e),
        snackPosition: SnackPosition.BOTTOM,
      );
      return null;
    } finally {
      isUploading.value = false;
    }
  }

  // --- RENAME, MOVE, DELETE FILE ---
  Future<bool> renameMaterial(
    MaterialModel material,
    String newNameInput, {
    String? activeFolderId,
  }) async {
    final cleanInput = newNameInput.trim();
    if (cleanInput.isEmpty) return false;

    final originalExt = p.extension(material.fileName);
    final finalName =
        cleanInput.toLowerCase().endsWith(originalExt.toLowerCase())
            ? cleanInput
            : '$cleanInput$originalExt';

    if (finalName == material.fileName) return true;

    try {
      final updated = await _repository.updateMaterial(
        id: material.id,
        fileName: finalName,
      );

      final idx = allMaterials.indexWhere((m) => m.id == material.id);
      if (idx != -1) {
        allMaterials[idx] = updated;
      }
      _syncDerivedLists(activeFolderId: activeFolderId);
      await _saveCache();

      Get.snackbar(
        'Sukses',
        'Nama file diubah menjadi "${updated.fileName}"',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Gagal Mengubah Nama',
        ApiClient.extractErrorMessage(e),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  Future<bool> moveMaterialToFolder(
    MaterialModel material,
    String? targetFolderId, {
    String? activeFolderId,
  }) async {
    try {
      final updated = await _repository.updateMaterial(
        id: material.id,
        updateFolder: true,
        folderId: targetFolderId,
      );

      final idx = allMaterials.indexWhere((m) => m.id == material.id);
      if (idx != -1) {
        allMaterials[idx] = updated;
      }
      _syncDerivedLists(activeFolderId: activeFolderId);
      await _saveCache();
      return true;
    } catch (e) {
      Get.snackbar(
        'Gagal Memindahkan File',
        ApiClient.extractErrorMessage(e),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  Future<bool> deleteMaterial(
    MaterialModel material, {
    String? activeFolderId,
  }) async {
    try {
      await _repository.deleteMaterial(material.id);
      allMaterials.removeWhere((m) => m.id == material.id);
      _syncDerivedLists(activeFolderId: activeFolderId);
      await _saveCache();
      Get.snackbar(
        'Terhapus',
        'File "${material.fileName}" berhasil dihapus.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Gagal Menghapus File',
        ApiClient.extractErrorMessage(e),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  Future<void> openNonImageMaterial(MaterialModel material) async {
    try {
      Get.snackbar(
        'Mengunduh',
        'Menyiapkan "${material.fileName}"...',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
      final cachedFile = await _repository.downloadToCache(material);
      final result = await OpenFilex.open(cachedFile.path);
      if (result.type != ResultType.done) {
        Get.snackbar(
          'Info',
          'Tidak dapat membuka file: ${result.message}',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Gagal Membuka File',
        ApiClient.extractErrorMessage(e),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // --- PEMBERSIHAN SAAT LOGOUT ---
  Future<void> clearLocalState() async {
    savedFolders.clear();
    allMaterials.clear();
    unorganizedFiles.clear();
    currentFolderFiles.clear();
    isOfflineCache.value = false;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cacheFoldersKey);
    await prefs.remove(_cacheFilesKey);
  }
}