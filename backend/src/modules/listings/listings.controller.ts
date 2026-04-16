// src/modules/listings/listings.controller.ts
import { Controller, Get, Post, Patch, Delete, Body, Param, Query, UseGuards, Req } from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { ListingsService } from './listings.service';

@ApiTags('Listings')
@Controller()
export class ListingsController {
  constructor(private svc: ListingsService) {}

  @Get('listings/nearby')
  getNearby(@Query() q: any) {
    return this.svc.getNearby(+q.lat, +q.lng, {
      radius_km: q.radius_km ? +q.radius_km : undefined,
      sort: q.sort, dietary: q.dietary ? (Array.isArray(q.dietary) ? q.dietary : [q.dietary]) : undefined,
      max_price: q.max_price ? +q.max_price : undefined,
      page: q.page ? +q.page : 1, limit: q.limit ? +q.limit : 20,
    });
  }

  @Get('listings/:id')
  findOne(@Param('id') id: string, @Query('lat') lat: string, @Query('lng') lng: string) {
    return this.svc.findOne(id, lat ? +lat : undefined, lng ? +lng : undefined);
  }

  @Post('stores/:storeId/listings')
  @UseGuards(AuthGuard('jwt')) @ApiBearerAuth()
  create(@Param('storeId') storeId: string, @Req() req: any, @Body() body: any) {
    return this.svc.create(storeId, req.user.sub, body);
  }

  @Patch('listings/:id')
  @UseGuards(AuthGuard('jwt')) @ApiBearerAuth()
  update(@Param('id') id: string, @Req() req: any, @Body() body: any) {
    return this.svc.update(id, req.user.sub, body);
  }

  @Delete('listings/:id')
  @UseGuards(AuthGuard('jwt')) @ApiBearerAuth()
  cancel(@Param('id') id: string, @Req() req: any) { return this.svc.cancel(id, req.user.sub); }

  @Get('stores/:storeId/listings')
  getByStore(@Param('storeId') storeId: string, @Query('status') status: string) {
    return this.svc.getByStore(storeId, status);
  }
}
