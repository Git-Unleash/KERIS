// src/main.ts
import 'dotenv/config'; // loads .env before anything else
import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module';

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
      `http://${process.env.LAN_IP ?? '192.168.137.164'}:3000`,
      `http://${process.env.LAN_IP ?? '192.168.137.164'}:8000`,
      'http://10.0.2.2:3000',
    ],
    credentials: true,
    methods: ['GET','POST','PUT','PATCH','DELETE','OPTIONS'],
    allowedHeaders: ['Content-Type','Authorization','X-Requested-With'],
  }); // [web:1055][web:1061][web:1066]

  // Proxy chatbot endpoints to FastAPI on 8000 (keeps Nest on 3000)
  if (process.env.PROXY_FASTAPI === 'true') {
    const fastApiBase =
      process.env.FASTAPI_BASE ??
      `http://${process.env.LAN_IP ?? '192.168.137.164'}:8000`;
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

  console.log(
    `Nest listening on http://0.0.0.0:3000 (LAN http://${process.env.LAN_IP ?? '192.168.137.164'}:3000)`,
  );
}
bootstrap();
