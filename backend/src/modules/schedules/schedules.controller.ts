import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Patch,
  Post,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiQuery, ApiTags } from '@nestjs/swagger';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import type { AuthUser } from '../../common/decorators/current-user.decorator';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CreateCustomTagDto } from './dto/create-custom-tag.dto';
import { CreateScheduleDto } from './dto/create-schedule.dto';
import { UpdateScheduleDto } from './dto/update-schedule.dto';
import { SchedulesService } from './schedules.service';

@ApiTags('Schedules')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('schedules')
export class SchedulesController {
  constructor(private readonly schedulesService: SchedulesService) {}

  // Route /tags diletakkan sebelum /:id agar tidak tertangkap sebagai parameter id
  @Get('tags')
  @ApiOperation({ summary: 'Daftar tag kategori kustom milik user' })
  findAllTags(@CurrentUser() user: AuthUser) {
    return this.schedulesService.findAllTags(user.userId);
  }

  @Post('tags')
  @ApiOperation({ summary: 'Tambah tag kategori kustom baru' })
  createTag(
    @CurrentUser() user: AuthUser,
    @Body() dto: CreateCustomTagDto,
  ) {
    return this.schedulesService.createTag(user.userId, dto);
  }

  @Delete('tags/:id')
  @ApiOperation({ summary: 'Hapus tag kategori kustom' })
  removeTag(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.schedulesService.removeTag(user.userId, id);
  }

  @Get()
  @ApiOperation({ summary: 'Ambil semua jadwal (opsional filter kategori)' })
  @ApiQuery({ name: 'category', required: false })
  findAll(
    @CurrentUser() user: AuthUser,
    @Query('category') category?: string,
  ) {
    return this.schedulesService.findAll(user.userId, category);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Ambil detail satu jadwal' })
  findOne(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.schedulesService.findOne(user.userId, id);
  }

  @Post()
  @ApiOperation({ summary: 'Buat jadwal baru' })
  create(@CurrentUser() user: AuthUser, @Body() dto: CreateScheduleDto) {
    return this.schedulesService.create(user.userId, dto);
  }

  @Patch(':id')
  @ApiOperation({ summary: 'Perbarui jadwal' })
  update(
    @CurrentUser() user: AuthUser,
    @Param('id') id: string,
    @Body() dto: UpdateScheduleDto,
  ) {
    return this.schedulesService.update(user.userId, id, dto);
  }

  @Delete(':id')
  @ApiOperation({ summary: 'Hapus jadwal' })
  remove(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.schedulesService.remove(user.userId, id);
  }
}