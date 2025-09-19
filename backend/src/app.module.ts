import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { OtpModule } from './otp/otp.module';
import { TtsModule } from './tts/tts.module';
import { ChatbotModule } from './chatbot/chatbot.module'; // <-- 1. Imported the new module


@Module({
  imports: [
    MongooseModule.forRoot('mongodb://localhost:27017/KERIS'),
    OtpModule,
    ChatbotModule,
    TtsModule,
  
  ],
  controllers: [AppController],
  providers: [AppService],
})
export class AppModule {}