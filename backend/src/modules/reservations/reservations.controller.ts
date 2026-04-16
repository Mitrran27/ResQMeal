// src/modules/reservations/reservations.controller.ts
import { Controller, Post, Get, Patch, Delete, Body, Param, Query, UseGuards, Req } from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { ReservationsService } from './reservations.service';

@ApiTags('Reservations')
@Controller('reservations')
@UseGuards(AuthGuard('jwt'))
@ApiBearerAuth()
export class ReservationsController {
  constructor(private svc: ReservationsService) {}

  @Post()            create(@Req() r: any, @Body() b: any) { return this.svc.create(r.user.sub, b); }
  @Get('me')         mine(@Req() r: any, @Query('status') s: string) { return this.svc.getMine(r.user.sub, s); }
  @Delete(':id')     cancel(@Param('id') id: string, @Req() r: any) { return this.svc.cancel(id, r.user.sub); }
  @Patch(':id/collected') collected(@Param('id') id: string, @Req() r: any) { return this.svc.markCollected(id, r.user.sub); }
  @Patch(':id/no-show')   noShow(@Param('id') id: string, @Req() r: any) { return this.svc.markNoShow(id, r.user.sub); }

  @Get('store/:storeId')
  forStore(@Param('storeId') sid: string, @Req() r: any, @Query('status') s: string) {
    return this.svc.getForStore(sid, r.user.sub, s);
  }
}
