// src/modules/auth/auth.service.ts
import { Injectable, UnauthorizedException, ConflictException, BadRequestException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { ConfigService } from '@nestjs/config';
import * as bcrypt from 'bcrypt';
import { DatabaseService } from '../../config/database.service';

@Injectable()
export class AuthService {
  constructor(private db: DatabaseService, private jwt: JwtService, private cfg: ConfigService) {}

  async register(name: string, email: string, password: string, role: 'customer'|'vendor') {
    const exists = await this.db.queryOne('SELECT id FROM users WHERE email=$1', [email.toLowerCase()]);
    if (exists) throw new ConflictException('Email already registered');
    const hash = await bcrypt.hash(password, 12);
    const user = await this.db.queryOne<any>(
      `INSERT INTO users(name,email,password_hash,role) VALUES($1,$2,$3,$4) RETURNING id,name,email,role`,
      [name, email.toLowerCase(), hash, role]
    );
    return this.tokens(user);
  }

  async login(email: string, password: string) {
    const user = await this.db.queryOne<any>(
      'SELECT id,name,email,password_hash,role,is_active FROM users WHERE email=$1', [email.toLowerCase()]
    );
    if (!user) throw new UnauthorizedException('Invalid credentials');
    if (!user.is_active) throw new UnauthorizedException('Account suspended');
    if (!user.password_hash) throw new BadRequestException('Please sign in with Google');
    const ok = await bcrypt.compare(password, user.password_hash);
    if (!ok) throw new UnauthorizedException('Invalid credentials');
    return this.tokens(user);
  }

  async refresh(token: string) {
    try {
      const p = this.jwt.verify(token, { secret: this.cfg.get('JWT_REFRESH_SECRET') });
      const user = await this.db.queryOne<any>('SELECT id,email,role,is_active FROM users WHERE id=$1', [p.sub]);
      if (!user?.is_active) throw new Error();
      return this.tokens(user);
    } catch { throw new UnauthorizedException('Invalid refresh token'); }
  }

  async updateFcm(userId: string, token: string) {
    await this.db.query('UPDATE users SET fcm_token=$1 WHERE id=$2', [token, userId]);
  }

  tokens(user: any) {
    const p = { sub: user.id, email: user.email, role: user.role };
    return {
      access_token: this.jwt.sign(p),
      refresh_token: this.jwt.sign(p, { secret: this.cfg.get('JWT_REFRESH_SECRET'), expiresIn: this.cfg.get('JWT_REFRESH_EXPIRY','30d') }),
      user: { id: user.id, name: user.name, email: user.email, role: user.role },
    };
  }
}
