import { Injectable } from '@nestjs/common';
import { Material, Prisma } from '@prisma/client';
import { PrismaService } from '../../../database/prisma.service';

@Injectable()
export class MaterialsRepository {
  constructor(private readonly prisma: PrismaService) {}

  findAllByUser(userId: string, folderId?: string | null): Promise<Material[]> {
    return this.prisma.material.findMany({
      where: {
        userId,
        ...(folderId !== undefined ? { folderId } : {}),
      },
      orderBy: { updatedAt: 'desc' },
    });
  }

  findOneByUser(id: string, userId: string): Promise<Material | null> {
    return this.prisma.material.findFirst({ where: { id, userId } });
  }

  create(data: Prisma.MaterialUncheckedCreateInput): Promise<Material> {
    return this.prisma.material.create({ data });
  }

  update(
    id: string,
    data: Prisma.MaterialUncheckedUpdateInput,
  ): Promise<Material> {
    return this.prisma.material.update({ where: { id }, data });
  }

  delete(id: string): Promise<Material> {
    return this.prisma.material.delete({ where: { id } });
  }
}