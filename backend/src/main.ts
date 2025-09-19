import * as dotenv from 'dotenv';
dotenv.config(); // Load environment variables at the very top

import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module';
import { ValidationPipe } from '@nestjs/common';

// Optional: only if you want Nest to forward chatbot calls to FastAPI:8000
// npm i http-proxy-middleware
import { createProxyMiddleware } from 'http-proxy-middleware';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);

  // CORS: allow local dev from LAN, emulator, and localhost
  app.enableCors({
    origin: [
      'http://localhost:3000',
      'http://127.0.0.1:3000',
      `http://${process.env.LAN_IP ?? '192.168.1.2'}:3000`,
      `http://${process.env.LAN_IP ?? '192.168.1.2'}:8000`,
      'http://10.0.2.2:3000',
    ],
    credentials: true,
    methods: ['GET','POST','PUT','PATCH','DELETE','OPTIONS'],
    allowedHeaders: ['Content-Type','Authorization','X-Requested-With'],
  }); // [web:1055][web:1061][web:1066]

  // Proxy chatbot endpoints to FastAPI on 8000 (keeps Nest on 3000)
  if (process.env.PROXY_FASTAPI === 'true') {
    const fastApiBase = process.env.FASTAPI_BASE ?? `http://${process.env.LAN_IP ?? '192.168.1.2'}:8000`;
    app.use(
      ['/chat', '/geo'],
      createProxyMiddleware({
        target: fastApiBase,
        changeOrigin: true,
        pathRewrite: (path) => path,
      }),
    ); // [web:1062][web:1072]
  }

  // Do not change ports: listen on 3000 at 0.0.0.0
  await app.listen(3000, '0.0.0.0'); // [web:1055]

  console.log(`Nest listening on http://0.0.0.0:3000 (LAN http://${process.env.LAN_IP ?? '192.168.1.2   '}:3000)`);
  // Enable CORS for frontend (KaiOS, web, etc.)
  app.enableCors();

  // Global validation (for DTOs)
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,            // Strip unknown properties
      forbidNonWhitelisted: true, // Throw error if extra fields
      transform: true,            // Auto-transform payloads to DTO instances
    }),
  );

  // Pick port from .env or fallback to 3000
  const port = process.env.PORT || 3000;

  // Bind to 0.0.0.0 so WSL (and other devices) can reach it
  await app.listen(port, '0.0.0.0');
  console.log(`🚀 Server is running on http://0.0.0.0:${port}`);
}
bootstrap();


