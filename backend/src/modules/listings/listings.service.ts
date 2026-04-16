// src/modules/listings/listings.service.ts
import { Injectable, NotFoundException, ForbiddenException, BadRequestException } from '@nestjs/common';
import { DatabaseService } from '../../config/database.service';
import { NotificationsService } from '../notifications/notifications.service';

@Injectable()
export class ListingsService {
  constructor(private db: DatabaseService, private notif: NotificationsService) {}

  async getNearby(lat: number, lng: number, opts: { radius_km?: number; sort?: string; dietary?: string[]; max_price?: number; page?: number; limit?: number }) {
    const { radius_km = 5, sort = 'distance', dietary, max_price, page = 1, limit = 20 } = opts;
    const offset = (page - 1) * limit;
    const sortMap: Record<string, string> = {
      distance: 'distance_km ASC', price: 'fl.discounted_price ASC',
      time: 'fl.pickup_end ASC', discount: 'fl.discount_pct DESC',
    };
    const conds = [
      `fl.status = 'active'`, `fl.pickup_end > NOW()`, `s.is_active = TRUE`,
      `ST_DWithin(s.location, ST_SetSRID(ST_MakePoint($2,$1),4326)::geography, $3*1000)`,
    ];
    const params: any[] = [lat, lng, radius_km];
    let idx = 4;
    if (dietary?.length) { conds.push(`fl.dietary_tags && $${idx}::text[]`); params.push(dietary); idx++; }
    if (max_price)        { conds.push(`fl.discounted_price <= $${idx}`);     params.push(max_price); idx++; }
    params.push(limit, offset);
    const rows = await this.db.queryMany(
      `SELECT fl.*, s.store_name, s.logo_url AS store_logo, s.rating_avg AS store_rating,
              s.rating_count AS store_rating_count, s.address AS store_address,
              ROUND(ST_Distance(s.location,ST_SetSRID(ST_MakePoint($2,$1),4326)::geography)/1000,2) AS distance_km
       FROM food_listings fl JOIN stores s ON s.id=fl.store_id
       WHERE ${conds.join(' AND ')}
       ORDER BY ${sortMap[sort] ?? 'distance_km ASC'}
       LIMIT $${idx} OFFSET $${idx+1}`, params
    );
    const total = await this.db.queryOne<{ count: string }>(
      `SELECT COUNT(*) FROM food_listings fl JOIN stores s ON s.id=fl.store_id WHERE ${conds.join(' AND ')}`,
      params.slice(0, -2)
    );
    return { data: rows, meta: { total: +( total?.count ?? 0), page, limit, pages: Math.ceil(+(total?.count ?? 0) / limit) } };
  }

  async findOne(id: string, lat?: number, lng?: number) {
    const distCol = lat && lng ? `, ROUND(ST_Distance(s.location,ST_SetSRID(ST_MakePoint($3,$2),4326)::geography)/1000,2) AS distance_km` : '';
    const l = await this.db.queryOne<any>(
      `SELECT fl.*, s.store_name, s.logo_url AS store_logo, s.rating_avg AS store_rating,
              s.address AS store_address, s.latitude AS store_lat, s.longitude AS store_lng,
              s.phone AS store_phone, s.operating_hours, s.tags AS store_tags${distCol}
       FROM food_listings fl JOIN stores s ON s.id=fl.store_id WHERE fl.id=$1`,
      lat ? [id, lat, lng] : [id]
    );
    if (!l) throw new NotFoundException('Listing not found');
    return l;
  }

  async create(storeId: string, vendorId: string, dto: any) {
    const store = await this.db.queryOne<any>('SELECT * FROM stores WHERE id=$1 AND user_id=$2', [storeId, vendorId]);
    if (!store) throw new ForbiddenException('Store not found or access denied');
    if (new Date(dto.pickup_start) >= new Date(dto.pickup_end)) throw new BadRequestException('pickup_end must be after pickup_start');
    if (+dto.discounted_price > +dto.original_price) throw new BadRequestException('discounted_price cannot exceed original_price');
    const listing = await this.db.queryOne<any>(
      `INSERT INTO food_listings(store_id,title,description,image_url,original_price,discounted_price,
         quantity_total,quantity_available,pickup_start,pickup_end,allergens,dietary_tags)
       VALUES($1,$2,$3,$4,$5,$6,$7,$7,$8,$9,$10,$11) RETURNING *`,
      [storeId, dto.title, dto.description, dto.image_url, dto.original_price, dto.discounted_price,
       dto.quantity_total, dto.pickup_start, dto.pickup_end, dto.allergens ?? [], dto.dietary_tags ?? []]
    );
    this.notif.notifyNearbyUsers(listing, store).catch(() => {});
    return listing;
  }

  async update(id: string, vendorId: string, dto: any) {
    const l = await this.db.queryOne<any>('SELECT fl.*,s.user_id FROM food_listings fl JOIN stores s ON s.id=fl.store_id WHERE fl.id=$1', [id]);
    if (!l) throw new NotFoundException();
    if (l.user_id !== vendorId) throw new ForbiddenException();
    const allowed = ['title','description','image_url','original_price','discounted_price','quantity_total','pickup_start','pickup_end','allergens','dietary_tags'];
    const fields: string[] = []; const vals: any[] = []; let i = 1;
    for (const k of allowed) { if (dto[k] !== undefined) { fields.push(`${k}=$${i++}`); vals.push(dto[k]); } }
    if (!fields.length) throw new BadRequestException('No valid fields');
    vals.push(id);
    return this.db.queryOne(`UPDATE food_listings SET ${fields.join(',')} WHERE id=$${i} RETURNING *`, vals);
  }

  async cancel(id: string, vendorId: string) {
    const l = await this.db.queryOne<any>('SELECT fl.id,s.user_id FROM food_listings fl JOIN stores s ON s.id=fl.store_id WHERE fl.id=$1', [id]);
    if (!l) throw new NotFoundException();
    if (l.user_id !== vendorId) throw new ForbiddenException();
    return this.db.queryOne(`UPDATE food_listings SET status='cancelled' WHERE id=$1 RETURNING id,status`, [id]);
  }

  async getByStore(storeId: string, status?: string) {
    return this.db.queryMany(
      `SELECT * FROM food_listings WHERE store_id=$1 ${status ? 'AND status=$2' : ''} ORDER BY created_at DESC`,
      status ? [storeId, status] : [storeId]
    );
  }
}
