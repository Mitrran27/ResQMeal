// src/modules/stores/stores.controller.ts
import { Controller, Get, Post, Patch, Body, Param, Query, UseGuards, Req } from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { StoresService } from './stores.service';

@ApiTags('Stores')
@Controller('stores')
export class StoresController {
  constructor(private svc: StoresService) {}

  @Post() @UseGuards(AuthGuard('jwt')) @ApiBearerAuth()
  create(@Req() req: any, @Body() body: any) { return this.svc.create(req.user.sub, body); }

  @Get('mine') @UseGuards(AuthGuard('jwt')) @ApiBearerAuth()
  mine(@Req() req: any) { return this.svc.findMine(req.user.sub); }

  @Get('search')
  search(@Query('q') q: string, @Query('lat') lat: string, @Query('lng') lng: string, @Query('radius') r: string) {
    return this.svc.search(q, lat?+lat:undefined, lng?+lng:undefined, r?+r:10);
  }

  @Get(':id') findOne(@Param('id') id: string) { return this.svc.findOne(id); }

  @Patch(':id') @UseGuards(AuthGuard('jwt')) @ApiBearerAuth()
  update(@Param('id') id: string, @Req() req: any, @Body() body: any) {
    return this.svc.update(id, req.user.sub, body);
  }
}
