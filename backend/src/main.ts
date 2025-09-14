import * as dotenv from 'dotenv';
dotenv.config(); // <-- add this at the very top

import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);

  // Enable CORS before starting the server
  app.enableCors();

  // Start listening on the port
  await app.listen(process.env.PORT ?? 3000);
  console.log(`Server is running on port ${process.env.PORT ?? 3000}`);
}
bootstrap();
