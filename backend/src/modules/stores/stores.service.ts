// src/modules/stores/stores.service.ts
import { Injectable, NotFoundException, ForbiddenException } from '@nestjs/common';
import { DatabaseService } from '../../config/database.service';

@Injectable()
export class StoresService {
  constructor(private db: DatabaseService) {}

  async create(vendorId: string, dto: any) {
    return this.db.queryOne<any>(
      `INSERT INTO stores(user_id,store_name,description,address,latitude,longitude,phone,tags)
       VALUES($1,$2,$3,$4,$5,$6,$7,$8) RETURNING *`,
      [vendorId,dto.store_name,dto.description,dto.address,dto.latitude,dto.longitude,dto.phone,dto.tags||[]]
    );
  }

  async findMine(vendorId: string) {
    return this.db.queryOne<any>('SELECT * FROM stores WHERE user_id=$1', [vendorId]);
  }

  async findOne(id: string) {
    const s = await this.db.queryOne<any>('SELECT * FROM stores WHERE id=$1', [id]);
    if (!s) throw new NotFoundException('Store not found');
    return s;
  }

  async update(id: string, vendorId: string, dto: any) {
    const s = await this.db.queryOne<any>('SELECT user_id FROM stores WHERE id=$1', [id]);
    if (!s) throw new NotFoundException();
    if (s.user_id !== vendorId) throw new ForbiddenException();
    const fields: string[] = [];
    const vals: any[] = [];
    let i = 1;
    for (const k of ['store_name','description','address','latitude','longitude','phone','logo_url','banner_url','tags','operating_hours']) {
      if (dto[k] !== undefined) { fields.push(`${k}=$${i++}`); vals.push(dto[k]); }
    }
    if (!fields.length) return this.findOne(id);
    vals.push(id);
    return this.db.queryOne(`UPDATE stores SET ${fields.join(',')} WHERE id=$${i} RETURNING *`, vals);
  }

  async search(q: string, lat?: number, lng?: number, radius = 10) {
    if (lat && lng) {
      return this.db.queryMany(
        `SELECT s.*, ROUND(ST_Distance(s.location,ST_SetSRID(ST_MakePoint($3,$2),4326)::geography)/1000,2) AS distance_km
         FROM stores s
         WHERE s.is_active=TRUE
           AND ST_DWithin(s.location,ST_SetSRID(ST_MakePoint($3,$2),4326)::geography,$4*1000)
           AND (store_name ILIKE $1 OR description ILIKE $1)
         ORDER BY distance_km`,
        [`%${q}%`,lat,lng,radius]
      );
    }
    return this.db.queryMany(
      `SELECT * FROM stores WHERE is_active=TRUE AND store_name ILIKE $1 LIMIT 20`, [`%${q}%`]
    );
  }
}
