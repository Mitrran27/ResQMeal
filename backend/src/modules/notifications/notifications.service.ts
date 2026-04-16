// src/modules/notifications/notifications.service.ts
import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { DatabaseService } from '../../config/database.service';
import * as admin from 'firebase-admin';

@Injectable()
export class NotificationsService {
  private readonly logger = new Logger('Notifications');
  private fcmReady = false;

  constructor(private db: DatabaseService, private cfg: ConfigService) {
    try {
      if (!admin.apps.length) {
        admin.initializeApp({ credential: admin.credential.cert({
          projectId: cfg.get('FIREBASE_PROJECT_ID'),
          privateKey: cfg.get<string>('FIREBASE_PRIVATE_KEY')?.replace(/\\n/g, '\n'),
          clientEmail: cfg.get('FIREBASE_CLIENT_EMAIL'),
        }) });
      }
      this.fcmReady = true;
    } catch { this.logger.warn('Firebase not configured — push disabled'); }
  }

  async sendToUser(userId: string, payload: { title: string; message: string; type: string; data?: any }) {
    await this.db.query(
      `INSERT INTO notifications(user_id,title,message,type,data) VALUES($1,$2,$3,$4,$5)`,
      [userId, payload.title, payload.message, payload.type, payload.data ?? {}]
    );
    if (this.fcmReady) {
      const user = await this.db.queryOne<{ fcm_token: string }>('SELECT fcm_token FROM users WHERE id=$1', [userId]);
      if (user?.fcm_token) this.sendFcm(user.fcm_token, payload).catch(() => {});
    }
  }

  async notifyNearbyUsers(listing: any, store: any) {
    const users = await this.db.queryMany<{ id: string; fcm_token: string }>(
      `SELECT DISTINCT u.id, u.fcm_token FROM users u
       LEFT JOIN user_locations ul ON ul.user_id=u.id AND ul.is_default=TRUE
       LEFT JOIN favorites f ON f.user_id=u.id AND f.store_id=$1
       WHERE u.role='customer' AND u.is_active=TRUE AND (
         f.store_id IS NOT NULL OR (ul.id IS NOT NULL AND
           ST_DWithin(ul.location,ST_SetSRID(ST_MakePoint($2,$3),4326)::geography,ul.radius_km*1000))
       ) LIMIT 500`,
      [store.id, store.longitude, store.latitude]
    );
    if (!users.length) return;
    const title = `New deal at ${store.store_name}!`;
    const message = `${listing.title} — RM${listing.discounted_price} (${Math.round(listing.discount_pct)}% off)`;
    if (users.length) {
      const vals = users.map((_,i) => `($${i*5+1},$${i*5+2},$${i*5+3},$${i*5+4},$${i*5+5})`).join(',');
      await this.db.query(
        `INSERT INTO notifications(user_id,title,message,type,data) VALUES ${vals}`,
        users.flatMap(u => [u.id, title, message, 'new_listing', { listing_id: listing.id, store_id: store.id }])
      );
    }
    if (this.fcmReady) {
      const tokens = users.filter(u => u.fcm_token).map(u => u.fcm_token);
      if (tokens.length) this.sendMulticast(tokens, title, message, { listing_id: listing.id }).catch(() => {});
    }
  }

  async getForUser(userId: string, page = 1, limit = 20) {
    const [items, unread] = await Promise.all([
      this.db.queryMany(`SELECT * FROM notifications WHERE user_id=$1 ORDER BY created_at DESC LIMIT $2 OFFSET $3`, [userId, limit, (page-1)*limit]),
      this.db.queryOne<{ count: string }>(`SELECT COUNT(*) FROM notifications WHERE user_id=$1 AND is_read=FALSE`, [userId]),
    ]);
    return { items, unread_count: +(unread?.count ?? 0) };
  }

  async markAllRead(userId: string) {
    await this.db.query(`UPDATE notifications SET is_read=TRUE WHERE user_id=$1 AND is_read=FALSE`, [userId]);
  }

  private sendFcm(token: string, p: any) {
    return admin.messaging().send({
      token, notification: { title: p.title, body: p.message },
      data: { type: p.type, ...Object.fromEntries(Object.entries(p.data ?? {}).map(([k,v]) => [k, String(v)])) },
      android: { priority: 'high' }, apns: { payload: { aps: { sound: 'default' } } },
    });
  }

  private async sendMulticast(tokens: string[], title: string, body: string, data: any) {
    for (let i = 0; i < tokens.length; i += 500) {
      await admin.messaging().sendEachForMulticast({
        tokens: tokens.slice(i, i+500),
        notification: { title, body },
        data: Object.fromEntries(Object.entries(data).map(([k,v]) => [k, String(v)])),
      }).catch(() => {});
    }
  }
}
