// src/modules/reviews/reviews.service.ts
import { Injectable, ForbiddenException, ConflictException } from '@nestjs/common';
import { DatabaseService } from '../../config/database.service';

@Injectable()
export class ReviewsService {
  constructor(private db: DatabaseService) {}

  async create(userId: string, dto: { store_id: string; reservation_id?: string; rating: number; comment?: string }) {
    const res = dto.reservation_id
      ? await this.db.queryOne<any>('SELECT id,status FROM reservations WHERE id=$1 AND user_id=$2', [dto.reservation_id, userId])
      : null;
    if (dto.reservation_id && (!res || res.status !== 'collected')) throw new ForbiddenException('Can only review after collecting');
    const dup = await this.db.queryOne('SELECT id FROM reviews WHERE user_id=$1 AND reservation_id=$2', [userId, dto.reservation_id]);
    if (dup) throw new ConflictException('Already reviewed');
    return this.db.queryOne(
      `INSERT INTO reviews(user_id,store_id,reservation_id,rating,comment) VALUES($1,$2,$3,$4,$5) RETURNING *`,
      [userId, dto.store_id, dto.reservation_id, dto.rating, dto.comment]
    );
  }

  async getForStore(storeId: string, page = 1, limit = 20) {
    return this.db.queryMany(
      `SELECT r.*,u.name AS customer_name,u.avatar_url AS customer_avatar
       FROM reviews r JOIN users u ON u.id=r.user_id
       WHERE r.store_id=$1 AND r.is_flagged=FALSE ORDER BY r.created_at DESC LIMIT $2 OFFSET $3`,
      [storeId, limit, (page-1)*limit]
    );
  }
}
