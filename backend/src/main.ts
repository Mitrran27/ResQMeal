import { NestFactory } from '@nestjs/core';
import { ValidationPipe, Logger } from '@nestjs/common';
import { SwaggerModule, DocumentBuilder } from '@nestjs/swagger';
import { ConfigService } from '@nestjs/config';
import helmet from 'helmet';
import { AppModule } from './app.module';

async function bootstrap() {
  const logger = new Logger('Bootstrap');
  const app = await NestFactory.create(AppModule);
  const cfg = app.get(ConfigService);
  const port = cfg.get<number>('PORT', 3000);
  const isDev = cfg.get('NODE_ENV') !== 'production';

  app.use(helmet());
  app.enableCors({ origin: cfg.get('CLIENT_URL', '*'), credentials: true });
  app.useGlobalPipes(new ValidationPipe({ whitelist: true, transform: true, forbidNonWhitelisted: true }));
  app.setGlobalPrefix('api');

  if (isDev) {
    const doc = new DocumentBuilder()
      .setTitle('ResQMeal API').setVersion('1.0').addBearerAuth()
      .addTag('Auth').addTag('Stores').addTag('Listings')
      .addTag('Reservations').addTag('Reviews').addTag('Favorites')
      .addTag('Notifications').addTag('Chat').addTag('Analytics')
      .build();
    SwaggerModule.setup('docs', app, SwaggerModule.createDocument(app, doc),
      { swaggerOptions: { persistAuthorization: true } });
    logger.log(`Swagger: http://localhost:${port}/docs`);
  }

  await app.listen(port);
  logger.log(`ResQMeal API running on :${port}`);
}
bootstrap();
