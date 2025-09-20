// src/main.ts
import 'dotenv/config'; // load env before anything else
import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module';
import { ValidationPipe } from '@nestjs/common';
import { createProxyMiddleware } from 'http-proxy-middleware';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);

  // Enable CORS (local dev, LAN, emulator, etc.)
  app.enableCors({
  origin: [
    // Local dev frontend (Vite)
    'http://localhost:5173',
    'http://127.0.0.1:5173',

    // Backend itself
    'http://localhost:3000',
    'http://127.0.0.1:3000',

    // LAN (for real devices)
    `http://${process.env.LAN_IP ?? '192.168.1.2'}:3000`,
    `http://${process.env.LAN_IP ?? '192.168.1.2'}:5173`,

    // Android emulator
    'http://10.0.2.2:3000',
  ],
  credentials: true,
  methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization', 'X-Requested-With'],
});


  // Global validation for DTOs
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,            // Strip unknown properties
      forbidNonWhitelisted: true, // Throw error if extra fields
      transform: true,            // Auto-transform payloads to DTO instances
    }),
  );

  // Optional: Proxy chatbot calls to FastAPI
  if (process.env.PROXY_FASTAPI === 'true') {
    const fastApiBase =
      process.env.FASTAPI_BASE ??
      `http://${process.env.LAN_IP ?? '192.168.1.2'}:8000`;

    app.use(
      ['/chat', '/geo'],
      createProxyMiddleware({
        target: fastApiBase,
        changeOrigin: true,
        pathRewrite: (path) => path,
      }),
    );
  }

  // Pick port from .env or fallback to 3000
  const port = process.env.PORT || 3000;

  // Bind to 0.0.0.0 so LAN/WSL/emulators can access
  await app.listen(port, '0.0.0.0');

  console.log(
    `🚀 Nest listening on http://0.0.0.0:${port} (LAN: http://${process.env.LAN_IP ?? '192.168.1.2'}:${port})`,
  );
}

bootstrap();
