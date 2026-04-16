// src/modules/notifications/notifications.controller.ts
import { Controller, Get, Patch, Query, UseGuards, Req } from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { NotificationsService } from './notifications.service';

@ApiTags('Notifications')
@Controller('notifications')
@UseGuards(AuthGuard('jwt'))
@ApiBearerAuth()
export class NotificationsController {
  constructor(private svc: NotificationsService) {}

  @Get()     getAll(@Req() req: any, @Query('page') p: string) { return this.svc.getForUser(req.user.sub, p ? +p : 1); }
  @Patch('read-all') markRead(@Req() req: any) { return this.svc.markAllRead(req.user.sub); }
}
