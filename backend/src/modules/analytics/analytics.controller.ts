// src/modules/analytics/analytics.controller.ts
import { Controller, Get, Param, Query, UseGuards, Req } from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { AnalyticsService } from './analytics.service';

@ApiTags('Analytics')
@Controller('analytics')
@UseGuards(AuthGuard('jwt'))
@ApiBearerAuth()
export class AnalyticsController {
  constructor(private svc: AnalyticsService) {}

  @Get(':storeId')
  get(@Param('storeId') sid: string, @Req() r: any, @Query('period') p: '7d'|'30d'|'90d') {
    return this.svc.getDashboard(sid, r.user.sub, p ?? '30d');
  }
}
