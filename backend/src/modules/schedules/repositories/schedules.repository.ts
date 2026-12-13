import { Injectable } from '@nestjs/common';
import { Prisma, Schedule } from '@prisma/client';
import { PrismaService } from '../../../database/prisma.service';

@Injectable()
export class SchedulesRepository {
  constructor(private readonly prisma: PrismaService) {}

  findAllByUser(userId: string, category?: string): Promise<Schedule[]> {
    return this.prisma.schedule.findMany({
      where: {
        userId,
        ...(category && category !== 'Semua' ? { category } : {}),
      },
      orderBy: { startTime: 'asc' },
    });
  }

  findOneByUser(id: string, userId: string): Promise<Schedule | null> {
    return this.prisma.schedule.findFirst({
      where: { id, userId },
    });
  }

  create(data: Prisma.ScheduleUncheckedCreateInput): Promise<Schedule> {
    return this.prisma.schedule.create({ data });
  }

  update(id: string, data: Prisma.ScheduleUpdateInput): Promise<Schedule> {
    return this.prisma.schedule.update({
      where: { id },
      data,
    });
  }

  delete(id: string): Promise<Schedule> {
    return this.prisma.schedule.delete({ where: { id } });
  }
}