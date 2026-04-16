// src/modules/chat/chat.service.ts
import { Injectable, ForbiddenException } from '@nestjs/common';
import { DatabaseService } from '../../config/database.service';

@Injectable()
export class ChatService {
  constructor(private db: DatabaseService) {}

  async getOrCreateChat(customerId: string, storeId: string, reservationId?: string) {
    const store = await this.db.queryOne<any>('SELECT user_id FROM stores WHERE id=$1', [storeId]);
    if (!store) throw new ForbiddenException('Store not found');
    let chat = await this.db.queryOne<any>(
      `SELECT * FROM chats WHERE customer_id=$1 AND store_id=$2 AND reservation_id IS NOT DISTINCT FROM $3`,
      [customerId, storeId, reservationId ?? null]
    );
    if (!chat) {
      chat = await this.db.queryOne<any>(
        `INSERT INTO chats(customer_id,vendor_id,store_id,reservation_id) VALUES($1,$2,$3,$4) RETURNING *`,
        [customerId, store.user_id, storeId, reservationId ?? null]
      );
    }
    return chat;
  }

  async getMyChats(userId: string) {
    return this.db.queryMany(
      `SELECT c.*,
        CASE WHEN c.customer_id=$1 THEN u2.name ELSE u1.name END AS other_name,
        CASE WHEN c.customer_id=$1 THEN u2.avatar_url ELSE u1.avatar_url END AS other_avatar,
        s.store_name, s.logo_url AS store_logo,
        CASE WHEN c.customer_id=$1 THEN c.customer_unread ELSE c.vendor_unread END AS my_unread
       FROM chats c
       JOIN users u1 ON u1.id=c.customer_id
       JOIN users u2 ON u2.id=c.vendor_id
       JOIN stores s ON s.id=c.store_id
       WHERE c.customer_id=$1 OR c.vendor_id=$1
       ORDER BY c.last_message_at DESC NULLS LAST`,
      [userId]
    );
  }

  async getMessages(chatId: string, userId: string, page = 1, limit = 50) {
    const chat = await this.db.queryOne<any>('SELECT * FROM chats WHERE id=$1', [chatId]);
    if (!chat || (chat.customer_id !== userId && chat.vendor_id !== userId)) throw new ForbiddenException();
    const messages = await this.db.queryMany(
      `SELECT m.*,u.name AS sender_name,u.avatar_url AS sender_avatar
       FROM messages m JOIN users u ON u.id=m.sender_id
       WHERE m.chat_id=$1 ORDER BY m.created_at DESC LIMIT $2 OFFSET $3`,
      [chatId, limit, (page-1)*limit]
    );
    // Mark as read
    const isCustomer = chat.customer_id === userId;
    await this.db.query(
      `UPDATE chats SET ${isCustomer ? 'customer_unread=0' : 'vendor_unread=0'} WHERE id=$1`, [chatId]
    );
    await this.db.query(`UPDATE messages SET is_read=TRUE WHERE chat_id=$1 AND sender_id!=$2`, [chatId, userId]);
    return messages.reverse();
  }
}
