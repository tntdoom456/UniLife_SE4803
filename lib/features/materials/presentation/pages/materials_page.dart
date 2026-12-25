import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;

import '../../../../core/network/api_config.dart';
import '../../data/models/material_model.dart';
import '../controllers/materials_controller.dart';
import 'camera_page.dart';

class MaterialsPage extends GetView<MaterialsController> {
  const MaterialsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: const Text('Materi & Tugas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Sinkronkan Materi',
            onPressed: () => controller.loadSavedFoldersAndPhotos(),
          ),
          IconButton(
            icon: const Icon(Icons.create_new_folder_outlined),
            tooltip: 'Buat Folder Baru',
            onPressed: () => _tampilkanDialogBuatFolder(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.blueAccent,
        onPressed: () => _ambilFotoMateri(context),
        icon: const Icon(Icons.camera_alt, color: Colors.white),
        label: const Text('Scan Materi', style: TextStyle(color: Colors.white)),
      ),
      body: Obx(() {
        if (controller.isLoading.value &&
            controller.savedFolders.isEmpty &&
            controller.allMaterials.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            if (controller.isUploading.value)
              const LinearProgressIndicator(minHeight: 3),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Folder Mata Kuliah',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: controller.isUploading.value
                              ? null
                              : () async {
                                  final files =
                                      await controller.pickAndUploadFiles();
                                  if (files.isNotEmpty) {
                                    Get.snackbar(
                                      'Sukses',
                                      '${files.length} file materi berhasil diunggah.',
                                      snackPosition: SnackPosition.BOTTOM,
                                    );
                                  }
                                },
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Upload Materi'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // GRID FOLDER MATA KULIAH
                    if (controller.savedFolders.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Text(
                            'Belum ada folder. Ketuk ikon folder di atas untuk membuat.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white60),
                          ),
                        ),
                      )
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: 1.15,
                        ),
                        itemCount: controller.savedFolders.length,
                        itemBuilder: (context, index) {
                          final folder = controller.savedFolders[index];
                          return _buildFolderCard(context, folder);
                        },
                      ),

                    // FILE DI LUAR FOLDER (UNORGANIZED)
                    if (controller.unorganizedFiles.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      const Divider(color: Colors.white24, thickness: 1),
                      const SizedBox(height: 12),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: 0.78,
                        ),
                        itemCount: controller.unorganizedFiles.length,
                        itemBuilder: (context, index) {
                          final item = controller.unorganizedFiles[index];
                          return _buildFileCard(
                            context,
                            item,
                            onMove: () =>
                                _tampilkanDialogPindahFolder(context, item),
                            onRename: () =>
                                _tampilkanDialogRenameFile(context, item),
                            onDelete: () =>
                                _konfirmasiHapusFile(context, item),
                          );
                        },
                      ),
                    ],

                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildFolderCard(BuildContext context, MaterialFolderModel folder) {
    return Card(
      color: const Color(0xFF2A2A2A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          controller.loadFilesInFolder(folder.id);
          Get.to(() => FolderDetailPage(folder: folder));
        },
        onLongPress: () => _konfirmasiHapusFolder(context, folder),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.folder_rounded, size: 52, color: Colors.amber),
              const SizedBox(height: 8),
              Text(
                folder.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                '${folder.fileCount} File',
                style: const TextStyle(fontSize: 12, color: Colors.white54),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _buildFileCard(
    BuildContext context,
    MaterialModel item, {
    VoidCallback? onMove,
    required VoidCallback onRename,
    required VoidCallback onDelete,
  }) {
    final fullUrl = ApiConfig.resolveFileUrl(item.fileUrl);

    return Card(
      color: const Color(0xFF2A2A2A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: InkWell(
              onTap: () => _bukaFile(item),
              child: item.isImage
                  ? Image.network(
                      fullUrl,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return const Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        );
                      },
                      errorBuilder: (_, __, ___) =>
                          _buildNonImagePreview(item.fileName),
                    )
                  : _buildNonImagePreview(item.fileName),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 6, 4, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.fileName,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  item.readableSize,
                  style: const TextStyle(fontSize: 10, color: Colors.white54),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.edit_outlined,
                        size: 18,
                        color: Colors.amber,
                      ),
                      tooltip: 'Ubah Nama',
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints:
                          const BoxConstraints(minWidth: 30, minHeight: 30),
                      onPressed: onRename,
                    ),
                    if (onMove != null)
                      IconButton(
                        icon: const Icon(
                          Icons.drive_file_move_outline,
                          size: 18,
                          color: Colors.blueAccent,
                        ),
                        tooltip: 'Pindahkan ke Folder',
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints:
                            const BoxConstraints(minWidth: 30, minHeight: 30),
                        onPressed: onMove,
                      ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 18,
                        color: Colors.redAccent,
                      ),
                      tooltip: 'Hapus',
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints:
                          const BoxConstraints(minWidth: 30, minHeight: 30),
                      onPressed: onDelete,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildNonImagePreview(String fileName) {
    final ext = p.extension(fileName).toLowerCase();
    IconData icon;
    Color color;
    String label = ext.replaceFirst('.', '').toUpperCase();

    if (ext == '.pdf') {
      icon = Icons.picture_as_pdf_rounded;
      color = Colors.redAccent;
    } else if (['.doc', '.docx'].contains(ext)) {
      icon = Icons.description_rounded;
      color = Colors.blueAccent;
    } else if (['.xls', '.xlsx', '.csv'].contains(ext)) {
      icon = Icons.table_chart_rounded;
      color = Colors.green;
    } else if (['.ppt', '.pptx'].contains(ext)) {
      icon = Icons.slideshow_rounded;
      color = Colors.orangeAccent;
    } else if (['.mp4', '.mov', '.avi', '.mkv'].contains(ext)) {
      icon = Icons.play_circle_fill_rounded;
      color = Colors.purpleAccent;
    } else if (['.mp3', '.wav', '.m4a', '.aac'].contains(ext)) {
      icon = Icons.audiotrack_rounded;
      color = Colors.tealAccent;
    } else {
      icon = Icons.insert_drive_file_rounded;
      color = Colors.grey;
      if (label.isEmpty) label = 'FILE';
    }

    return Container(
      color: const Color(0xFF1E1E1E),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 48, color: color),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Future<void> _bukaFile(MaterialModel item) async {
    if (item.isImage) {
      Get.to(() => PhotoPreviewPage(material: item));
    } else {
      await Get.find<MaterialsController>().openNonImageMaterial(item);
    }
  }

  Future<void> _ambilFotoMateri(BuildContext context) async {
    final savedPath = await Get.to<String>(() => const CameraPage());
    if (savedPath == null) return;

    final uploaded = await controller.uploadScannedFile(savedPath);
    if (uploaded == null) return;

    if (controller.savedFolders.isNotEmpty && context.mounted) {
      await _tampilkanDialogPindahFolder(context, uploaded);
    } else {
      Get.snackbar(
        'Sukses',
        'Foto materi berhasil diunggah ke server.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _tampilkanDialogBuatFolder(BuildContext context) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _MaterialTextInputDialog(
        title: 'Buat Folder Mata Kuliah',
        hintText: 'Contoh: Struktur Data',
        confirmLabel: 'Buat',
      ),
    );

    if (name != null && name.isNotEmpty) {
      await Future.delayed(const Duration(milliseconds: 220));
      await controller.createNewFolder(name);
    }
  }

  static Future<void> _tampilkanDialogRenameFile(
    BuildContext context,
    MaterialModel item, {
    String? activeFolderId,
  }) async {
    final controller = Get.find<MaterialsController>();
    final currentBaseName = p.basenameWithoutExtension(item.fileName);
    final ext = p.extension(item.fileName);

    final newName = await showDialog<String>(
      context: context,
      builder: (_) => _MaterialTextInputDialog(
        title: 'Ubah Nama File',
        initialValue: currentBaseName,
        labelText: 'Nama File',
        suffixText: ext,
        confirmLabel: 'Simpan',
      ),
    );

    if (newName != null && newName.isNotEmpty) {
      await Future.delayed(const Duration(milliseconds: 220));
      await controller.renameMaterial(
        item,
        newName,
        activeFolderId: activeFolderId,
      );
    }
  }

  static Future<void> _tampilkanDialogPindahFolder(
    BuildContext context,
    MaterialModel item, {
    String? activeFolderId,
  }) async {
    final controller = Get.find<MaterialsController>();
    const moveOutSentinel = '__UNORGANIZED__';

    final selectedId = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pindahkan ke Folder Mata Kuliah',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              if (item.folderId != null)
                ListTile(
                  leading: const Icon(
                    Icons.folder_off_outlined,
                    color: Colors.white60,
                  ),
                  title: const Text('Keluarkan dari Folder'),
                  onTap: () => Navigator.pop(ctx, moveOutSentinel),
                ),
              ...controller.savedFolders
                  .where((f) => f.id != item.folderId)
                  .map((folder) {
                return ListTile(
                  leading: const Icon(Icons.folder, color: Colors.amber),
                  title: Text(folder.name),
                  onTap: () => Navigator.pop(ctx, folder.id),
                );
              }),
            ],
          ),
        ),
      ),
    );

    if (selectedId == null) return;

    await Future.delayed(const Duration(milliseconds: 220));
    final targetId = selectedId == moveOutSentinel ? null : selectedId;
    final ok = await controller.moveMaterialToFolder(
      item,
      targetId,
      activeFolderId: activeFolderId,
    );

    if (ok) {
      final folderName = targetId == null
          ? 'luar folder'
          : controller.savedFolders
                  .firstWhereOrNull((f) => f.id == targetId)
                  ?.name ??
              'folder';
      Get.snackbar(
        'Berhasil',
        'File dipindahkan ke $folderName',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  static Future<void> _konfirmasiHapusFile(
    BuildContext context,
    MaterialModel item, {
    String? activeFolderId,
  }) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Hapus File?'),
        content: Text('Hapus file "${item.fileName}" secara permanen?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin == true) {
      await Future.delayed(const Duration(milliseconds: 200));
      await Get.find<MaterialsController>().deleteMaterial(
        item,
        activeFolderId: activeFolderId,
      );
    }
  }

  Future<void> _konfirmasiHapusFolder(
    BuildContext context,
    MaterialFolderModel folder,
  ) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Hapus Folder?'),
        content: Text(
          'Seluruh file di dalam folder "${folder.name}" juga akan terhapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin == true) {
      await Future.delayed(const Duration(milliseconds: 220));
      await controller.deleteFolder(folder);
    }
  }
}

class FolderDetailPage extends GetView<MaterialsController> {
  final MaterialFolderModel folder;

  const FolderDetailPage({super.key, required this.folder});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: Text(folder.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Sinkronkan',
            onPressed: () =>
                controller.loadSavedFoldersAndPhotos(activeFolderId: folder.id),
          ),
          TextButton.icon(
            onPressed: () async {
              final files = await controller.pickAndUploadFiles(
                targetFolderId: folder.id,
              );
              if (files.isNotEmpty) {
                Get.snackbar(
                  'Sukses',
                  '${files.length} file ditambahkan ke ${folder.name}',
                  snackPosition: SnackPosition.BOTTOM,
                );
              }
            },
            icon: const Icon(Icons.add, color: Colors.blueAccent, size: 18),
            label: const Text(
              'Upload',
              style: TextStyle(color: Colors.blueAccent),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.blueAccent,
        onPressed: () async {
          final savedPath = await Get.to<String>(() => const CameraPage());
          if (savedPath != null) {
            final uploaded = await controller.uploadScannedFile(
              savedPath,
              targetFolderId: folder.id,
            );
            if (uploaded != null) {
              Get.snackbar(
                'Sukses',
                'Foto ditambahkan ke folder ${folder.name}',
                snackPosition: SnackPosition.BOTTOM,
              );
            }
          }
        },
        icon: const Icon(Icons.camera_alt, color: Colors.white),
        label: const Text('Scan Materi', style: TextStyle(color: Colors.white)),
      ),
      body: Obx(() {
        final files = controller.currentFolderFiles;

        return Column(
          children: [
            if (controller.isUploading.value)
              const LinearProgressIndicator(minHeight: 3),
            Expanded(
              child: files.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.folder_open,
                              size: 64,
                              color: Colors.white38,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Folder ini masih kosong.\nKetuk "+ Upload" di atas atau "Scan Materi" di bawah.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white60),
                            ),
                          ],
                        ),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: 0.78,
                      ),
                      itemCount: files.length,
                      itemBuilder: (context, index) {
                        final item = files[index];
                        return MaterialsPage._buildFileCard(
                          context,
                          item,
                          onMove: () =>
                              MaterialsPage._tampilkanDialogPindahFolder(
                            context,
                            item,
                            activeFolderId: folder.id,
                          ),
                          onRename: () =>
                              MaterialsPage._tampilkanDialogRenameFile(
                            context,
                            item,
                            activeFolderId: folder.id,
                          ),
                          onDelete: () => MaterialsPage._konfirmasiHapusFile(
                            context,
                            item,
                            activeFolderId: folder.id,
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      }),
    );
  }
}

class PhotoPreviewPage extends StatelessWidget {
  final MaterialModel material;

  const PhotoPreviewPage({super.key, required this.material});

  @override
  Widget build(BuildContext context) {
    final fullUrl = ApiConfig.resolveFileUrl(material.fileUrl);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(material.fileName),
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.8,
          maxScale: 4.0,
          child: Image.network(
            fullUrl,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const CircularProgressIndicator();
            },
            errorBuilder: (_, __, ___) => const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.broken_image_outlined, size: 56, color: Colors.white54),
                SizedBox(height: 10),
                Text(
                  'Gagal memuat gambar dari server',
                  style: TextStyle(color: Colors.white60),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MaterialTextInputDialog extends StatefulWidget {
  final String title;
  final String initialValue;
  final String? hintText;
  final String? labelText;
  final String? suffixText;
  final String confirmLabel;

  const _MaterialTextInputDialog({
    required this.title,
    this.initialValue = '',
    this.hintText,
    this.labelText,
    this.suffixText,
    required this.confirmLabel,
  });

  @override
  State<_MaterialTextInputDialog> createState() =>
      _MaterialTextInputDialogState();
}

class _MaterialTextInputDialogState extends State<_MaterialTextInputDialog> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _tutup([String? value]) {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1E1E1E),
      title: Text(widget.title),
      content: TextField(
        controller: _ctrl,
        decoration: InputDecoration(
          hintText: widget.hintText,
          labelText: widget.labelText,
          suffixText: widget.suffixText,
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(onPressed: () => _tutup(), child: const Text('Batal')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blueAccent,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            final clean = _ctrl.text.trim();
            if (clean.isEmpty) return;
            _tutup(clean);
          },
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}