import * as dotenv from 'dotenv';
dotenv.config(); // Load environment variables first

import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);

  // Enable CORS for frontend (KaiOS, web, etc.)
  app.enableCors();

  // Pick port from .env or fallback to 3000
  const port = process.env.PORT || 3000;

  // Bind to 0.0.0.0 so WSL (and other devices) can reach it
  await app.listen(port, '0.0.0.0');
  console.log(`🚀 Server is running on http://0.0.0.0:${port}`);
}
bootstrap();
