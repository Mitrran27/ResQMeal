// src/modules/analytics/analytics.service.ts
import { Injectable, ForbiddenException } from '@nestjs/common';
import { DatabaseService } from '../../config/database.service';

@Injectable()
export class AnalyticsService {
  constructor(private db: DatabaseService) {}

  async getDashboard(storeId: string, vendorId: string, period: '7d'|'30d'|'90d' = '30d') {
    const store = await this.db.queryOne('SELECT id FROM stores WHERE id=$1 AND user_id=$2', [storeId, vendorId]);
    if (!store) throw new ForbiddenException();
    const days = { '7d': 7, '30d': 30, '90d': 90 }[period];
    const [summary, daily, topListings, resStats, recentReviews] = await Promise.all([
      this.summary(storeId, days),
      this.daily(storeId, days),
      this.topListings(storeId, days),
      this.resStats(storeId, days),
      this.recentReviews(storeId),
    ]);
    return { summary, daily, top_listings: topListings, reservation_stats: resStats, recent_reviews: recentReviews };
  }

  private summary(storeId: string, days: number) {
    return this.db.queryOne(
      `SELECT COALESCE(SUM(a.total_revenue),0) AS revenue, COALESCE(SUM(a.total_sales),0) AS orders,
              COALESCE(SUM(a.items_sold),0) AS items_sold, COALESCE(SUM(a.items_wasted),0) AS items_wasted,
              COALESCE(SUM(a.no_show_count),0) AS no_shows,
              ROUND(CASE WHEN SUM(a.total_sales)+SUM(a.no_show_count)>0
                THEN (SUM(a.no_show_count)::numeric/(SUM(a.total_sales)+SUM(a.no_show_count)))*100 ELSE 0 END,1) AS no_show_rate,
              s.rating_avg, s.rating_count,
              (SELECT COUNT(DISTINCT user_id) FROM reservations WHERE store_id=$1 AND status='collected') AS total_customers,
              (SELECT COUNT(*) FROM food_listings WHERE store_id=$1 AND status='active') AS active_listings
       FROM analytics a JOIN stores s ON s.id=$1
       WHERE a.store_id=$1 AND a.date>=CURRENT_DATE-$2::int GROUP BY s.rating_avg,s.rating_count`,
      [storeId, days]
    );
  }

  private daily(storeId: string, days: number) {
    return this.db.queryMany(
      `SELECT d.date::text, COALESCE(a.total_revenue,0) AS revenue, COALESCE(a.total_sales,0) AS orders,
              COALESCE(a.items_sold,0) AS items_sold, COALESCE(a.items_wasted,0) AS items_wasted
       FROM generate_series(CURRENT_DATE-$2::int,CURRENT_DATE,'1 day'::interval) d(date)
       LEFT JOIN analytics a ON a.store_id=$1 AND a.date=d.date::date ORDER BY d.date`,
      [storeId, days]
    );
  }

  private topListings(storeId: string, days: number) {
    return this.db.queryMany(
      `SELECT fl.title,fl.image_url,fl.discounted_price,
              COUNT(r.id) AS order_count,COALESCE(SUM(r.quantity),0) AS units_sold,COALESCE(SUM(r.total_price),0) AS revenue
       FROM food_listings fl LEFT JOIN reservations r ON r.listing_id=fl.id AND r.status='collected' AND r.collected_at>=CURRENT_DATE-$2::int
       WHERE fl.store_id=$1 GROUP BY fl.id ORDER BY units_sold DESC NULLS LAST LIMIT 5`,
      [storeId, days]
    );
  }

  private resStats(storeId: string, days: number) {
    return this.db.queryOne(
      `SELECT COUNT(*) FILTER(WHERE status='reserved') AS pending,
              COUNT(*) FILTER(WHERE status='collected') AS collected,
              COUNT(*) FILTER(WHERE status='cancelled') AS cancelled,
              COUNT(*) FILTER(WHERE status='no_show') AS no_show
       FROM reservations WHERE store_id=$1 AND reserved_at>=CURRENT_DATE-$2::int`,
      [storeId, days]
    );
  }

  private recentReviews(storeId: string) {
    return this.db.queryMany(
      `SELECT r.*,u.name AS customer_name,u.avatar_url FROM reviews r JOIN users u ON u.id=r.user_id
       WHERE r.store_id=$1 AND r.is_flagged=FALSE ORDER BY r.created_at DESC LIMIT 10`, [storeId]
    );
  }
}
