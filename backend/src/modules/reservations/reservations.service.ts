// src/modules/reservations/reservations.service.ts
import { Injectable, NotFoundException, BadRequestException, ForbiddenException, ConflictException } from '@nestjs/common';
import { DatabaseService } from '../../config/database.service';
import { NotificationsService } from '../notifications/notifications.service';
import { v4 as uuid } from 'uuid';

@Injectable()
export class ReservationsService {
  constructor(private db: DatabaseService, private notif: NotificationsService) {}

  async create(userId: string, dto: { listing_id: string; quantity: number; notes?: string }) {
    return this.db.transaction(async (client) => {
      const lr = await client.query<any>(
        `SELECT fl.*,s.user_id AS vendor_id,s.store_name,s.id AS store_id
         FROM food_listings fl JOIN stores s ON s.id=fl.store_id WHERE fl.id=$1 FOR UPDATE`, [dto.listing_id]
      );
      const l = lr.rows[0];
      if (!l) throw new NotFoundException('Listing not found');
      if (l.status !== 'active') throw new BadRequestException('Listing is not available');
      if (new Date(l.pickup_end) < new Date()) throw new BadRequestException('Pickup window has passed');
      if (l.quantity_available < dto.quantity) throw new BadRequestException(`Only ${l.quantity_available} available`);
      const dup = await client.query(`SELECT id FROM reservations WHERE user_id=$1 AND listing_id=$2 AND status='reserved'`, [userId, dto.listing_id]);
      if (dup.rows.length) throw new ConflictException('You already reserved this item');
      const r = await client.query<any>(
        `INSERT INTO reservations(user_id,listing_id,store_id,quantity,total_price,notes,qr_code)
         VALUES($1,$2,$3,$4,$5,$6,$7) RETURNING *`,
        [userId, dto.listing_id, l.store_id, dto.quantity, l.discounted_price * dto.quantity, dto.notes, `resqmeal://qr/${uuid()}`]
      );
      this.notif.sendToUser(l.vendor_id, { title: 'New Reservation!', message: `${dto.quantity}x ${l.title}`, type: 'reservation_confirmed', data: { reservation_id: r.rows[0].id } }).catch(() => {});
      return { ...r.rows[0], listing: l };
    });
  }

  async markCollected(id: string, vendorId: string) {
    const r = await this.db.queryOne<any>('SELECT r.*,s.user_id AS vendor_id FROM reservations r JOIN stores s ON s.id=r.store_id WHERE r.id=$1', [id]);
    if (!r) throw new NotFoundException();
    if (r.vendor_id !== vendorId) throw new ForbiddenException();
    if (r.status !== 'reserved') throw new BadRequestException('Not in reserved state');
    const updated = await this.db.queryOne(`UPDATE reservations SET status='collected',collected_at=NOW() WHERE id=$1 RETURNING *`, [id]);
    this.notif.sendToUser(r.user_id, { title: 'Collected! 🎉', message: 'Your food has been collected. Enjoy!', type: 'order_collected', data: { reservation_id: id } }).catch(() => {});
    await this.db.query(
      `INSERT INTO analytics(store_id,date,total_sales,total_revenue,items_sold) VALUES($1,CURRENT_DATE,1,$2,$3)
       ON CONFLICT(store_id,date) DO UPDATE SET total_sales=analytics.total_sales+1,total_revenue=analytics.total_revenue+$2,items_sold=analytics.items_sold+$3`,
      [r.store_id, r.total_price, r.quantity]
    );
    return updated;
  }

  async markNoShow(id: string, vendorId: string) {
    const r = await this.db.queryOne<any>('SELECT r.*,s.user_id AS vendor_id FROM reservations r JOIN stores s ON s.id=r.store_id WHERE r.id=$1', [id]);
    if (!r) throw new NotFoundException();
    if (r.vendor_id !== vendorId) throw new ForbiddenException();
    if (r.status !== 'reserved') throw new BadRequestException();
    await this.db.query(`INSERT INTO analytics(store_id,date,no_show_count) VALUES($1,CURRENT_DATE,1) ON CONFLICT(store_id,date) DO UPDATE SET no_show_count=analytics.no_show_count+1`, [r.store_id]);
    return this.db.queryOne(`UPDATE reservations SET status='no_show' WHERE id=$1 RETURNING *`, [id]);
  }

  async cancel(id: string, userId: string) {
    const r = await this.db.queryOne<any>('SELECT * FROM reservations WHERE id=$1 AND user_id=$2', [id, userId]);
    if (!r) throw new NotFoundException();
    if (r.status !== 'reserved') throw new BadRequestException('Cannot cancel');
    return this.db.queryOne(`UPDATE reservations SET status='cancelled',cancelled_at=NOW() WHERE id=$1 RETURNING *`, [id]);
  }

  async getMine(userId: string, status?: string) {
    return this.db.queryMany(
      `SELECT r.*,fl.title AS listing_title,fl.image_url AS listing_image,fl.pickup_start,fl.pickup_end,
              s.store_name,s.address AS store_address,s.logo_url AS store_logo,s.latitude AS store_lat,s.longitude AS store_lng
       FROM reservations r JOIN food_listings fl ON fl.id=r.listing_id JOIN stores s ON s.id=r.store_id
       WHERE r.user_id=$1 ${status ? 'AND r.status=$2' : ''} ORDER BY r.reserved_at DESC`,
      status ? [userId, status] : [userId]
    );
  }

  async getForStore(storeId: string, vendorId: string, status?: string) {
    const s = await this.db.queryOne('SELECT id FROM stores WHERE id=$1 AND user_id=$2', [storeId, vendorId]);
    if (!s) throw new ForbiddenException();
    return this.db.queryMany(
      `SELECT r.*,u.name AS customer_name,u.phone AS customer_phone,fl.title AS listing_title,fl.image_url AS listing_image
       FROM reservations r JOIN users u ON u.id=r.user_id JOIN food_listings fl ON fl.id=r.listing_id
       WHERE r.store_id=$1 ${status ? 'AND r.status=$2' : ''} ORDER BY r.reserved_at DESC`,
      status ? [storeId, status] : [storeId]
    );
  }
}
