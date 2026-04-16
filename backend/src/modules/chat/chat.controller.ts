// src/modules/chat/chat.controller.ts
import { Controller, Post, Get, Param, Query, Body, UseGuards, Req } from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { ChatService } from './chat.service';

@ApiTags('Chat')
@Controller('chats')
@UseGuards(AuthGuard('jwt'))
@ApiBearerAuth()
export class ChatController {
  constructor(private svc: ChatService) {}

  @Get()  getMyChats(@Req() r: any) { return this.svc.getMyChats(r.user.sub); }

  @Post('start')
  start(@Req() r: any, @Body() b: { store_id: string; reservation_id?: string }) {
    return this.svc.getOrCreateChat(r.user.sub, b.store_id, b.reservation_id);
  }

  @Get(':chatId/messages')
  messages(@Param('chatId') id: string, @Req() r: any, @Query('page') p: string) {
    return this.svc.getMessages(id, r.user.sub, p ? +p : 1);
  }
}
