import {
  BadRequestException,
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { CreateCustomTagDto } from './dto/create-custom-tag.dto';
import { CreateScheduleDto } from './dto/create-schedule.dto';
import { UpdateScheduleDto } from './dto/update-schedule.dto';
import { CustomTagsRepository } from './repositories/custom-tags.repository';
import { SchedulesRepository } from './repositories/schedules.repository';

@Injectable()
export class SchedulesService {
  constructor(
    private readonly schedulesRepo: SchedulesRepository,
    private readonly customTagsRepo: CustomTagsRepository,
  ) {}

  findAll(userId: string, category?: string) {
    return this.schedulesRepo.findAllByUser(userId, category);
  }

  async findOne(userId: string, id: string) {
    const schedule = await this.schedulesRepo.findOneByUser(id, userId);
    if (!schedule) {
      throw new NotFoundException('Jadwal tidak ditemukan');
    }
    return schedule;
  }

  create(userId: string, dto: CreateScheduleDto) {
    const start = new Date(dto.startTime);
    const end = new Date(dto.endTime);

    if (end <= start) {
      throw new BadRequestException('Waktu selesai harus setelah waktu mulai');
    }

    return this.schedulesRepo.create({
      userId,
      subject: dto.subject.trim(),
      location: dto.location?.trim() ?? '',
      category: dto.category?.trim() || 'Kuliah',
      startTime: start,
      endTime: end,
      recurrenceRule: dto.recurrenceRule?.trim() || null,
    });
  }

  async update(userId: string, id: string, dto: UpdateScheduleDto) {
    const existing = await this.findOne(userId, id);

    const start = dto.startTime ? new Date(dto.startTime) : existing.startTime;
    const end = dto.endTime ? new Date(dto.endTime) : existing.endTime;

    if (end <= start) {
      throw new BadRequestException('Waktu selesai harus setelah waktu mulai');
    }

    return this.schedulesRepo.update(existing.id, {
      ...(dto.subject !== undefined ? { subject: dto.subject.trim() } : {}),
      ...(dto.location !== undefined ? { location: dto.location.trim() } : {}),
      ...(dto.category !== undefined ? { category: dto.category.trim() } : {}),
      ...(dto.startTime !== undefined ? { startTime: start } : {}),
      ...(dto.endTime !== undefined ? { endTime: end } : {}),
      ...(dto.recurrenceRule !== undefined
        ? { recurrenceRule: dto.recurrenceRule?.trim() || null }
        : {}),
    });
  }

  async remove(userId: string, id: string) {
    const existing = await this.findOne(userId, id);
    await this.schedulesRepo.delete(existing.id);
    return { message: 'Jadwal berhasil dihapus', id: existing.id };
  }

  // --- Custom Tags ---
  findAllTags(userId: string) {
    return this.customTagsRepo.findAllByUser(userId);
  }

  async createTag(userId: string, dto: CreateCustomTagDto) {
    const cleanName = dto.name.trim();
    const exists = await this.customTagsRepo.findByUserAndName(
      userId,
      cleanName,
    );
    if (exists) {
      throw new ConflictException(`Tag "${cleanName}" sudah ada`);
    }

    return this.customTagsRepo.create({
      userId,
      name: cleanName,
      colorHex: dto.colorHex.toUpperCase(),
    });
  }

  async removeTag(userId: string, id: string) {
    const tag = await this.customTagsRepo.findOneByUser(id, userId);
    if (!tag) {
      throw new NotFoundException('Tag kustom tidak ditemukan');
    }
    await this.customTagsRepo.delete(tag.id);
    return { message: 'Tag berhasil dihapus', id: tag.id };
  }
}