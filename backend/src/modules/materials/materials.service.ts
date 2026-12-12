import {
  BadRequestException,
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import * as fs from 'fs/promises';
import * as path from 'path';
import { CreateFolderDto } from './dto/create-folder.dto';
import { UpdateMaterialDto } from './dto/update-material.dto';
import { FoldersRepository } from './repositories/folders.repository';
import { MaterialsRepository } from './repositories/materials.repository';

@Injectable()
export class MaterialsService {
  constructor(
    private readonly foldersRepo: FoldersRepository,
    private readonly materialsRepo: MaterialsRepository,
  ) {}

  // --- Folders ---
  async findAllFolders(userId: string) {
    const folders = await this.foldersRepo.findAllByUser(userId);
    return folders.map((f) => ({
      id: f.id,
      name: f.name,
      fileCount: f._count.materials,
      createdAt: f.createdAt,
    }));
  }

  async createFolder(userId: string, dto: CreateFolderDto) {
    const cleanName = dto.name.trim();
    const exists = await this.foldersRepo.findByUserAndName(userId, cleanName);
    if (exists) {
      throw new ConflictException(`Folder "${cleanName}" sudah ada`);
    }

    return this.foldersRepo.create({
      userId,
      name: cleanName,
    });
  }

  async removeFolder(userId: string, folderId: string) {
    const folder = await this.foldersRepo.findOneByUserWithFiles(
      folderId,
      userId,
    );
    if (!folder) {
      throw new NotFoundException('Folder tidak ditemukan');
    }

    // Hapus file fisik yang ada di dalam folder tersebut
    for (const file of folder.materials) {
      await this.deletePhysicalFile(file.fileUrl);
    }

    await this.foldersRepo.delete(folder.id);
    return { message: `Folder "${folder.name}" beserta isinya berhasil dihapus` };
  }

  // --- Files / Materials ---
  findAllMaterials(userId: string, folderQuery?: string) {
    if (folderQuery === 'unorganized') {
      return this.materialsRepo.findAllByUser(userId, null);
    }
    if (folderQuery) {
      return this.materialsRepo.findAllByUser(userId, folderQuery);
    }
    return this.materialsRepo.findAllByUser(userId);
  }

  async uploadMaterial(
    userId: string,
    file: Express.Multer.File,
    folderId?: string,
  ) {
    if (!file) {
      throw new BadRequestException('File wajib diunggah pada field "file"');
    }

    const cleanFolderId = folderId?.trim() || null;
    if (cleanFolderId) {
      const folder = await this.foldersRepo.findOneByUserWithFiles(
        cleanFolderId,
        userId,
      );
      if (!folder) {
        await this.deletePhysicalFile(`/uploads/${file.filename}`);
        throw new NotFoundException('Folder tujuan tidak ditemukan');
      }
    }

    return this.materialsRepo.create({
      userId,
      folderId: cleanFolderId,
      fileName: file.originalname,
      fileUrl: `/uploads/${file.filename}`,
      mimeType: file.mimetype,
      fileSize: file.size,
    });
  }

  async updateMaterial(
    userId: string,
    id: string,
    dto: UpdateMaterialDto,
  ) {
    const existing = await this.materialsRepo.findOneByUser(id, userId);
    if (!existing) {
      throw new NotFoundException('File materi tidak ditemukan');
    }

    if (dto.folderId !== undefined && dto.folderId !== null) {
      const folder = await this.foldersRepo.findOneByUserWithFiles(
        dto.folderId,
        userId,
      );
      if (!folder) {
        throw new NotFoundException('Folder tujuan tidak ditemukan');
      }
    }

    return this.materialsRepo.update(existing.id, {
      ...(dto.fileName !== undefined ? { fileName: dto.fileName.trim() } : {}),
      ...(dto.folderId !== undefined ? { folderId: dto.folderId } : {}),
    });
  }

  async removeMaterial(userId: string, id: string) {
    const existing = await this.materialsRepo.findOneByUser(id, userId);
    if (!existing) {
      throw new NotFoundException('File materi tidak ditemukan');
    }

    await this.deletePhysicalFile(existing.fileUrl);
    await this.materialsRepo.delete(existing.id);
    return { message: 'File materi berhasil dihapus', id: existing.id };
  }

  private async deletePhysicalFile(fileUrl: string) {
    try {
      const filename = path.basename(fileUrl);
      const fullPath = path.join(process.cwd(), 'uploads', filename);
      await fs.unlink(fullPath);
    } catch {
      // Abaikan jika file fisik sudah tidak ada di disk
    }
  }
}