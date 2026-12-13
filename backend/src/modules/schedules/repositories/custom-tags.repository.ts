import { Injectable } from '@nestjs/common';
import { CustomTag, Prisma } from '@prisma/client';
import { PrismaService } from '../../../database/prisma.service';

@Injectable()
export class CustomTagsRepository {
  constructor(private readonly prisma: PrismaService) {}

  findAllByUser(userId: string): Promise<CustomTag[]> {
    return this.prisma.customTag.findMany({
      where: { userId },
      orderBy: { createdAt: 'asc' },
    });
  }

  findByUserAndName(userId: string, name: string): Promise<CustomTag | null> {
    return this.prisma.customTag.findUnique({
      where: { userId_name: { userId, name } },
    });
  }

  findOneByUser(id: string, userId: string): Promise<CustomTag | null> {
    return this.prisma.customTag.findFirst({ where: { id, userId } });
  }

  create(data: Prisma.CustomTagUncheckedCreateInput): Promise<CustomTag> {
    return this.prisma.customTag.create({ data });
  }

  delete(id: string): Promise<CustomTag> {
    return this.prisma.customTag.delete({ where: { id } });
  }
}