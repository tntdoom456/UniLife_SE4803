import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Put,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiQuery, ApiTags } from '@nestjs/swagger';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import type { AuthUser } from '../../common/decorators/current-user.decorator';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { UpsertWellnessLogDto } from './dto/upsert-wellness-log.dto';
import { WellnessService } from './wellness.service';

@ApiTags('Wellness')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('wellness')
export class WellnessController {
  constructor(private readonly wellnessService: WellnessService) {}

  @Get('logs')
  @ApiOperation({ summary: 'Riwayat check-in kesehatan harian' })
  @ApiQuery({ name: 'limit', required: false, example: 30 })
  findHistory(
    @CurrentUser() user: AuthUser,
    @Query('limit') limit?: string,
  ) {
    const parsedLimit = limit ? Number(limit) : 30;
    return this.wellnessService.findHistory(
      user.userId,
      Number.isNaN(parsedLimit) ? 30 : parsedLimit,
    );
  }

  @Get('logs/:date')
  @ApiOperation({ summary: 'Ambil log wellness berdasarkan tanggal (YYYY-MM-DD)' })
  findByDate(@CurrentUser() user: AuthUser, @Param('date') date: string) {
    return this.wellnessService.findByDate(user.userId, date);
  }

  @Put('logs')
  @ApiOperation({ summary: 'Simpan atau perbarui check-in kesehatan harian' })
  upsertLog(
    @CurrentUser() user: AuthUser,
    @Body() dto: UpsertWellnessLogDto,
  ) {
    return this.wellnessService.upsertLog(user.userId, dto);
  }

  @Delete('logs/:date')
  @ApiOperation({ summary: 'Hapus log wellness pada tanggal tertentu' })
  removeByDate(@CurrentUser() user: AuthUser, @Param('date') date: string) {
    return this.wellnessService.removeByDate(user.userId, date);
  }
}