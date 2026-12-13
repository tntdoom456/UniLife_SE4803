import { ApiPropertyOptional } from '@nestjs/swagger';
import { IsOptional, IsString, IsUUID, ValidateIf } from 'class-validator';

export class UpdateMaterialDto {
  @ApiPropertyOptional({ example: 'Catatan_Pertemuan_1.pdf' })
  @IsString()
  @IsOptional()
  fileName?: string;

  @ApiPropertyOptional({
    example: 'uuid-folder-atau-null',
    nullable: true,
    description: 'Kirim null untuk mengeluarkan file dari folder',
  })
  @IsOptional()
  @ValidateIf((_obj, value) => value !== null)
  @IsUUID()
  folderId?: string | null;
}