// src/modules/favorites/favorites.service.ts
import { Injectable } from '@nestjs/common';
import { DatabaseService } from '../../config/database.service';

@Injectable()
export class FavoritesService {
  constructor(private db: DatabaseService) {}

  async toggle(userId: string, storeId: string) {
    const existing = await this.db.queryOne('SELECT id FROM favorites WHERE user_id=$1 AND store_id=$2', [userId, storeId]);
    if (existing) {
      await this.db.query('DELETE FROM favorites WHERE user_id=$1 AND store_id=$2', [userId, storeId]);
      return { favorited: false };
    }
    await this.db.query('INSERT INTO favorites(user_id,store_id) VALUES($1,$2) ON CONFLICT DO NOTHING', [userId, storeId]);
    return { favorited: true };
  }

  async getMine(userId: string) {
    return this.db.queryMany(
      `SELECT f.*,s.store_name,s.logo_url,s.address,s.rating_avg,s.rating_count,s.tags
       FROM favorites f JOIN stores s ON s.id=f.store_id WHERE f.user_id=$1 ORDER BY f.created_at DESC`, [userId]
    );
  }

  async isFavorited(userId: string, storeId: string) {
    const r = await this.db.queryOne('SELECT id FROM favorites WHERE user_id=$1 AND store_id=$2', [userId, storeId]);
    return { favorited: !!r };
  }
}
