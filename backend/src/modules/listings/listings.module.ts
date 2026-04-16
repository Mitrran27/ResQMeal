// src/modules/listings/listings.module.ts
import { Module } from '@nestjs/common';
import { ListingsService } from './listings.service';
import { ListingsController } from './listings.controller';
import { NotificationsModule } from '../notifications/notifications.module';

@Module({ imports: [NotificationsModule], providers: [ListingsService], controllers: [ListingsController], exports: [ListingsService] })
export class ListingsModule {}
