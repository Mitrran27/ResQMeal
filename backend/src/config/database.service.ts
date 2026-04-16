// src/config/database.service.ts
import { Injectable, OnModuleInit, OnModuleDestroy, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Pool, PoolClient } from 'pg';

@Injectable()
export class DatabaseService implements OnModuleInit, OnModuleDestroy {
  private pool: Pool;
  private readonly logger = new Logger('Database');

  constructor(private cfg: ConfigService) {}

  async onModuleInit() {
    this.pool = new Pool({
      connectionString: this.cfg.get<string>('DATABASE_URL'),
      max: 20,
      ssl: this.cfg.get('NODE_ENV') === 'production' ? { rejectUnauthorized: false } : false,
    });
    this.pool.on('error', (e) => this.logger.error('Pool error', e));
    const client = await this.pool.connect();
    await client.query('SELECT 1');
    client.release();
    this.logger.log('PostgreSQL connected');
  }

  async onModuleDestroy() { await this.pool.end(); }

  async query<T = any>(sql: string, params?: any[]) {
    return this.pool.query<T>(sql, params);
  }

  async queryOne<T = any>(sql: string, params?: any[]): Promise<T | null> {
    const r = await this.pool.query<T>(sql, params);
    return r.rows[0] ?? null;
  }

  async queryMany<T = any>(sql: string, params?: any[]): Promise<T[]> {
    const r = await this.pool.query<T>(sql, params);
    return r.rows;
  }

  async transaction<T>(fn: (client: PoolClient) => Promise<T>): Promise<T> {
    const client = await this.pool.connect();
    try {
      await client.query('BEGIN');
      const result = await fn(client);
      await client.query('COMMIT');
      return result;
    } catch (e) {
      await client.query('ROLLBACK');
      throw e;
    } finally {
      client.release();
    }
  }
}
