// src/modules/chat/chat.gateway.ts
import { WebSocketGateway, WebSocketServer, SubscribeMessage, OnGatewayConnection, OnGatewayDisconnect, ConnectedSocket, MessageBody } from '@nestjs/websockets';
import { Server, Socket } from 'socket.io';
import { JwtService } from '@nestjs/jwt';
import { Logger } from '@nestjs/common';
import { DatabaseService } from '../../config/database.service';

@WebSocketGateway({ cors: { origin: '*' }, namespace: '/chat' })
export class ChatGateway implements OnGatewayConnection, OnGatewayDisconnect {
  @WebSocketServer() server: Server;
  private readonly logger = new Logger('ChatGateway');
  private online = new Map<string, string>(); // userId -> socketId

  constructor(private jwt: JwtService, private db: DatabaseService) {}

  async handleConnection(client: Socket) {
    try {
      const token = client.handshake.auth?.token ?? client.handshake.headers?.authorization?.split(' ')[1];
      const payload = this.jwt.verify(token);
      client.data.userId = payload.sub;
      this.online.set(payload.sub, client.id);
      client.join(`user:${payload.sub}`);
    } catch { client.disconnect(); }
  }

  handleDisconnect(client: Socket) {
    if (client.data.userId) this.online.delete(client.data.userId);
  }

  @SubscribeMessage('join_chat')
  async joinChat(@ConnectedSocket() c: Socket, @MessageBody() d: { chat_id: string }) {
    const chat = await this.db.queryOne<any>('SELECT id FROM chats WHERE id=$1 AND (customer_id=$2 OR vendor_id=$2)', [d.chat_id, c.data.userId]);
    if (!chat) return { error: 'Unauthorized' };
    c.join(`chat:${d.chat_id}`);
    return { success: true };
  }

  @SubscribeMessage('send_message')
  async sendMessage(@ConnectedSocket() c: Socket, @MessageBody() d: { chat_id: string; message: string }) {
    if (!c.data.userId) return { error: 'Unauthorized' };
    const chat = await this.db.queryOne<any>('SELECT * FROM chats WHERE id=$1 AND (customer_id=$2 OR vendor_id=$2)', [d.chat_id, c.data.userId]);
    if (!chat) return { error: 'Chat not found' };
    const msg = await this.db.queryOne<any>(
      `INSERT INTO messages(chat_id,sender_id,message) VALUES($1,$2,$3) RETURNING *`,
      [d.chat_id, c.data.userId, d.message]
    );
    this.server.to(`chat:${d.chat_id}`).emit('new_message', msg);
    const recipientId = chat.customer_id === c.data.userId ? chat.vendor_id : chat.customer_id;
    this.server.to(`user:${recipientId}`).emit('chat_notification', { chat_id: d.chat_id, message: d.message });
    return { success: true, message: msg };
  }

  @SubscribeMessage('typing')
  handleTyping(@ConnectedSocket() c: Socket, @MessageBody() d: { chat_id: string; is_typing: boolean }) {
    c.to(`chat:${d.chat_id}`).emit('user_typing', { user_id: c.data.userId, is_typing: d.is_typing });
  }
}
