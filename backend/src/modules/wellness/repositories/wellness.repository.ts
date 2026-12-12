import { Injectable } from '@nestjs/common';
import { Prisma, WellnessLog } from '@prisma/client';
import { PrismaService } from '../../../database/prisma.service';

@Injectable()
export class WellnessRepository {
  constructor(private readonly prisma: PrismaService) {}

  findHistoryByUser(userId: string, limit = 30): Promise<WellnessLog[]> {
    return this.prisma.wellnessLog.findMany({
      where: { userId },
      orderBy: { logDate: 'desc' },
      take: limit,
    });
  }

  findByUserAndDate(userId: string, logDate: string): Promise<WellnessLog | null> {
    return this.prisma.wellnessLog.findUnique({
      where: { userId_logDate: { userId, logDate } },
    });
  }

  upsertByDate(
    userId: string,
    logDate: string,
    createData: Prisma.WellnessLogUncheckedCreateInput,
    updateData: Prisma.WellnessLogUpdateInput,
  ): Promise<WellnessLog> {
    return this.prisma.wellnessLog.upsert({
      where: { userId_logDate: { userId, logDate } },
      create: createData,
      update: updateData,
    });
  }

  delete(id: string): Promise<WellnessLog> {
    return this.prisma.wellnessLog.delete({ where: { id } });
  }
}