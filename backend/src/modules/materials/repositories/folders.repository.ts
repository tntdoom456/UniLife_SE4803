import { Injectable } from '@nestjs/common';
import { MaterialFolder, Prisma } from '@prisma/client';
import { PrismaService } from '../../../database/prisma.service';

@Injectable()
export class FoldersRepository {
  constructor(private readonly prisma: PrismaService) {}

  findAllByUser(userId: string) {
    return this.prisma.materialFolder.findMany({
      where: { userId },
      include: {
        _count: { select: { materials: true } },
      },
      orderBy: { name: 'asc' },
    });
  }

  findByUserAndName(
    userId: string,
    name: string,
  ): Promise<MaterialFolder | null> {
    return this.prisma.materialFolder.findUnique({
      where: { userId_name: { userId, name } },
    });
  }

  findOneByUserWithFiles(id: string, userId: string) {
    return this.prisma.materialFolder.findFirst({
      where: { id, userId },
      include: { materials: true },
    });
  }

  create(data: Prisma.MaterialFolderUncheckedCreateInput): Promise<MaterialFolder> {
    return this.prisma.materialFolder.create({ data });
  }

  delete(id: string): Promise<MaterialFolder> {
    return this.prisma.materialFolder.delete({ where: { id } });
  }
}