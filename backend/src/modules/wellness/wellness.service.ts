import { Injectable, NotFoundException } from '@nestjs/common';
import { UpsertWellnessLogDto } from './dto/upsert-wellness-log.dto';
import { WellnessRepository } from './repositories/wellness.repository';

@Injectable()
export class WellnessService {
  constructor(private readonly wellnessRepo: WellnessRepository) {}

  findHistory(userId: string, limit = 30) {
    const safeLimit = Math.min(Math.max(limit, 1), 100);
    return this.wellnessRepo.findHistoryByUser(userId, safeLimit);
  }

  async findByDate(userId: string, logDate: string) {
    const log = await this.wellnessRepo.findByUserAndDate(userId, logDate);
    if (!log) {
      throw new NotFoundException(`Catatan wellness untuk ${logDate} belum ada`);
    }
    return log;
  }

  upsertLog(userId: string, dto: UpsertWellnessLogDto) {
    const mealsCount =
      Number(dto.hadBreakfast) + Number(dto.hadLunch) + Number(dto.hadDinner);
    const score = this.calculateScore(
      dto.mood,
      dto.waterGlasses,
      dto.sleepHours,
      mealsCount,
    );

    const payload = {
      mood: dto.mood,
      waterGlasses: dto.waterGlasses,
      sleepHours: dto.sleepHours,
      sleepReminderActive: dto.sleepReminderActive ?? true,
      hadBreakfast: dto.hadBreakfast,
      hadLunch: dto.hadLunch,
      hadDinner: dto.hadDinner,
      mealsCount,
      score,
      note: dto.note?.trim() ?? '',
    };

    return this.wellnessRepo.upsertByDate(
      userId,
      dto.logDate,
      { userId, logDate: dto.logDate, ...payload },
      payload,
    );
  }

  async removeByDate(userId: string, logDate: string) {
    const existing = await this.findByDate(userId, logDate);
    await this.wellnessRepo.delete(existing.id);
    return { message: `Log wellness ${logDate} berhasil dihapus` };
  }

  private calculateScore(
    mood: string,
    waterGlasses: number,
    sleepHours: number,
    mealsCount: number,
  ): number {
    const moodMap: Record<string, number> = {
      Semangat: 25,
      Senang: 22,
      Biasa: 16,
      Lelah: 10,
      Stres: 5,
    };
    const moodScore = moodMap[mood] ?? 12;

    const waterRatio = Math.min(Math.max(waterGlasses / 8, 0), 1);
    const waterScore = Math.round(waterRatio * 25);

    let sleepScore: number;
    if (sleepHours >= 7 && sleepHours <= 9) {
      sleepScore = 25;
    } else if (sleepHours >= 5 && sleepHours < 7) {
      sleepScore = 15;
    } else if (sleepHours > 9) {
      sleepScore = 18;
    } else {
      sleepScore = Math.min(Math.max(Math.round(sleepHours * 2.5), 0), 12);
    }

    const mealScore = Math.round((mealsCount / 3) * 25);
    return Math.min(Math.max(moodScore + waterScore + sleepScore + mealScore, 0), 100);
  }
}