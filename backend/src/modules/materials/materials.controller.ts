import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Patch,
  Post,
  Query,
  UploadedFile,
  UseGuards,
  UseInterceptors,
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import {
  ApiBearerAuth,
  ApiBody,
  ApiConsumes,
  ApiOperation,
  ApiQuery,
  ApiTags,
} from '@nestjs/swagger';
import * as fs from 'fs';
import { diskStorage } from 'multer';
import * as path from 'path';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import type { AuthUser } from '../../common/decorators/current-user.decorator';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CreateFolderDto } from './dto/create-folder.dto';
import { UpdateMaterialDto } from './dto/update-material.dto';
import { MaterialsService } from './materials.service';

const uploadDir = path.join(process.cwd(), 'uploads');
fs.mkdirSync(uploadDir, { recursive: true });

@ApiTags('Materials')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('materials')
export class MaterialsController {
  constructor(private readonly materialsService: MaterialsService) {}

  @Get('folders')
  @ApiOperation({ summary: 'Daftar folder mata kuliah beserta jumlah filenya' })
  findAllFolders(@CurrentUser() user: AuthUser) {
    return this.materialsService.findAllFolders(user.userId);
  }

  @Post('folders')
  @ApiOperation({ summary: 'Buat folder mata kuliah baru' })
  createFolder(
    @CurrentUser() user: AuthUser,
    @Body() dto: CreateFolderDto,
  ) {
    return this.materialsService.createFolder(user.userId, dto);
  }

  @Delete('folders/:id')
  @ApiOperation({ summary: 'Hapus folder beserta seluruh file di dalamnya' })
  removeFolder(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.materialsService.removeFolder(user.userId, id);
  }

  @Get()
  @ApiOperation({
    summary:
      'Daftar file materi (isi folderId=unorganized untuk file di luar folder)',
  })
  @ApiQuery({ name: 'folderId', required: false })
  findAllMaterials(
    @CurrentUser() user: AuthUser,
    @Query('folderId') folderId?: string,
  ) {
    return this.materialsService.findAllMaterials(user.userId, folderId);
  }

  @Post('upload')
  @ApiOperation({ summary: 'Unggah file materi atau hasil scan (multipart)' })
  @ApiConsumes('multipart/form-data')
  @ApiBody({
    schema: {
      type: 'object',
      properties: {
        file: { type: 'string', format: 'binary' },
        folderId: { type: 'string', nullable: true },
      },
      required: ['file'],
    },
  })
  @UseInterceptors(
    FileInterceptor('file', {
      storage: diskStorage({
        destination: uploadDir,
        filename: (_req, file, cb) => {
          const ext = path.extname(file.originalname);
          const uniqueName = `${Date.now()}-${Math.round(Math.random() * 1e6)}${ext}`;
          cb(null, uniqueName);
        },
      }),
      limits: { fileSize: 20 * 1024 * 1024 }, // Maksimal 20 MB
    }),
  )
  uploadMaterial(
    @CurrentUser() user: AuthUser,
    @UploadedFile() file: Express.Multer.File,
    @Body('folderId') folderId?: string,
  ) {
    return this.materialsService.uploadMaterial(user.userId, file, folderId);
  }

  @Patch(':id')
  @ApiOperation({ summary: 'Ubah nama file atau pindahkan ke folder lain' })
  updateMaterial(
    @CurrentUser() user: AuthUser,
    @Param('id') id: string,
    @Body() dto: UpdateMaterialDto,
  ) {
    return this.materialsService.updateMaterial(user.userId, id, dto);
  }

  @Delete(':id')
  @ApiOperation({ summary: 'Hapus satu file materi' })
  removeMaterial(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.materialsService.removeMaterial(user.userId, id);
  }
}