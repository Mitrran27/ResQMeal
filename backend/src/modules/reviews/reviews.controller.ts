// src/modules/reviews/reviews.controller.ts
import { Controller, Post, Get, Body, Param, Query, UseGuards, Req } from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { ReviewsService } from './reviews.service';

@ApiTags('Reviews')
@Controller()
export class ReviewsController {
  constructor(private svc: ReviewsService) {}

  @Post('reviews') @UseGuards(AuthGuard('jwt')) @ApiBearerAuth()
  create(@Req() r: any, @Body() b: any) { return this.svc.create(r.user.sub, b); }

  @Get('stores/:id/reviews')
  getForStore(@Param('id') id: string, @Query('page') p: string) { return this.svc.getForStore(id, p ? +p : 1); }
}
