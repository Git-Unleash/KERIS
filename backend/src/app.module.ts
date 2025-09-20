import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { OtpModule } from './otp/otp.module';
import { TtsModule } from './tts/tts.module';
import { ChatbotModule } from './chatbot/chatbot.module'; // <-- 1. Imported the new module
import { HistoryModule } from './chatbot/history/history.module';
import { DevModule } from './dev/dev.module';
import { AuthModule } from './auth/auth.module';
import { AdminModule } from './admin/admin.module';
import { DoctorModule } from './doctor/doctor.module';
import { PatientModule } from './patient/patient.module';  // 👈 import Patient
import { HeatmapModule } from './heatmap/heatmap.module';  // 👈 import Patient
import { VisitModule } from './history/visit.module';
import { UsersModule } from './chatbot/users/users.module';



@Module({
  imports: [
    MongooseModule.forRoot('mongodb://localhost:27017/KERIS'),
    OtpModule,
    ChatbotModule,
    TtsModule,
    HistoryModule,
    UsersModule,
    DevModule,
    AuthModule,
    AdminModule,
    DoctorModule,
    PatientModule,
    HeatmapModule,
    VisitModule,   // 👈 add here
  ],
  controllers: [AppController],
  providers: [AppService],
})
export class AppModule {}