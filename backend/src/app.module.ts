import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { OtpModule } from './otp/otp.module';
import { DevModule } from './dev/dev.module';
import { AuthModule } from './auth/auth.module';
import { AdminModule } from './admin/admin.module';
import { DoctorModule } from './doctor/doctor.module';
import { PatientModule } from './patient/patient.module';  // 👈 import Patient
import { HeatmapModule } from './heatmap/heatmap.module';  // 👈 import Patient
import { VisitModule } from './history/visit.module';
import { TtsModule } from './tts/tts.module';
import { HistoryModule } from './chatbot/history/history.module';
import { UsersModule } from './chatbot/users/users.module';

@Module({
  imports: [
    MongooseModule.forRoot('mongodb://localhost:27017/KERIS'),
    OtpModule,
    DevModule,
    AuthModule,
    AdminModule,
    HistoryModule,    // This should import from ./chatbot/history/history.module
    UsersModule,
    DoctorModule,
    PatientModule,
    HeatmapModule,
    TtsModule,
    VisitModule,   // 👈 add here
  ],
  controllers: [AppController],
  providers: [AppService],
})
export class AppModule {}
