// src/modules/users/users.controller.ts
import { Controller, Get, Patch, Body, UseGuards, Req } from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { UsersService } from './users.service';

@ApiTags('Users')
@Controller('users')
@UseGuards(AuthGuard('jwt'))
@ApiBearerAuth()
export class UsersController {
  constructor(private svc: UsersService) {}

  @Get('profile')    getProfile(@Req() r: any)           { return this.svc.getProfile(r.user.sub); }
  @Patch('profile')  updateProfile(@Req() r: any, @Body() b: any) { return this.svc.updateProfile(r.user.sub, b); }
  @Patch('location') updateLocation(@Req() r: any, @Body() b: any) {
    return this.svc.updateLocation(r.user.sub, +b.lat, +b.lng, b.radius_km ? +b.radius_km : 5);
  }
}
