// src/modules/users/users.service.ts
import { Injectable } from '@nestjs/common';
import { DatabaseService } from '../../config/database.service';

@Injectable()
export class UsersService {
  constructor(private db: DatabaseService) {}

  async getProfile(userId: string) {
    return this.db.queryOne(
      `SELECT id,name,email,role,phone,avatar_url,is_verified,created_at FROM users WHERE id=$1`, [userId]
    );
  }

  async updateProfile(userId: string, dto: { name?: string; phone?: string; avatar_url?: string }) {
    const fields: string[] = []; const vals: any[] = []; let i = 1;
    for (const k of ['name','phone','avatar_url']) {
      if (dto[k] !== undefined) { fields.push(`${k}=$${i++}`); vals.push(dto[k]); }
    }
    if (!fields.length) return this.getProfile(userId);
    vals.push(userId);
    return this.db.queryOne(
      `UPDATE users SET ${fields.join(',')} WHERE id=$${i} RETURNING id,name,email,role,phone,avatar_url`, vals
    );
  }

  async updateLocation(userId: string, lat: number, lng: number, radius_km = 5) {
    await this.db.query(
      `INSERT INTO user_locations(user_id,latitude,longitude,radius_km) VALUES($1,$2,$3,$4)
       ON CONFLICT(user_id,label) DO UPDATE SET latitude=$2,longitude=$3,radius_km=$4,updated_at=NOW()`,
      [userId, lat, lng, radius_km]
    );
    return { success: true };
  }
}
