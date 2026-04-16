// src/modules/favorites/favorites.controller.ts
import { Controller, Post, Get, Param, UseGuards, Req } from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { FavoritesService } from './favorites.service';

@ApiTags('Favorites')
@Controller('favorites')
@UseGuards(AuthGuard('jwt'))
@ApiBearerAuth()
export class FavoritesController {
  constructor(private svc: FavoritesService) {}

  @Get()             getMine(@Req() r: any) { return this.svc.getMine(r.user.sub); }
  @Post(':storeId')  toggle(@Req() r: any, @Param('storeId') sid: string) { return this.svc.toggle(r.user.sub, sid); }
  @Get(':storeId')   check(@Req() r: any, @Param('storeId') sid: string) { return this.svc.isFavorited(r.user.sub, sid); }
}
