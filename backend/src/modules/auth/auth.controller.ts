// src/modules/auth/auth.controller.ts
import { Controller, Post, Body, UseGuards, Req, Get, Patch } from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { AuthService } from './auth.service';
import { IsEmail, IsString, MinLength, IsIn } from 'class-validator';

export class RegisterDto {
  @IsString() name: string;
  @IsEmail() email: string;
  @MinLength(8) password: string;
  @IsIn(['customer','vendor']) role: 'customer'|'vendor';
}
export class LoginDto { @IsEmail() email: string; @IsString() password: string; }
export class RefreshDto { @IsString() refresh_token: string; }
export class FcmDto { @IsString() fcm_token: string; }

@ApiTags('Auth')
@Controller('auth')
export class AuthController {
  constructor(private auth: AuthService) {}

  @Post('register') register(@Body() b: RegisterDto) {
    return this.auth.register(b.name, b.email, b.password, b.role);
  }
  @Post('login') login(@Body() b: LoginDto) { return this.auth.login(b.email, b.password); }
  @Post('refresh') refresh(@Body() b: RefreshDto) { return this.auth.refresh(b.refresh_token); }

  @Get('google') @UseGuards(AuthGuard('google')) googleInit() {}
  @Get('google/callback') @UseGuards(AuthGuard('google')) googleCb(@Req() req: any) {
    return this.auth.tokens(req.user);
  }

  @Patch('fcm-token') @UseGuards(AuthGuard('jwt')) @ApiBearerAuth()
  fcm(@Req() req: any, @Body() b: FcmDto) { return this.auth.updateFcm(req.user.sub, b.fcm_token); }

  @Get('me') @UseGuards(AuthGuard('jwt')) @ApiBearerAuth()
  me(@Req() req: any) { return req.user; }
}

// ── JWT Strategy ─────────────────────────────────────────────
// src/modules/auth/jwt.strategy.ts (inlined here for brevity, split in real project)
