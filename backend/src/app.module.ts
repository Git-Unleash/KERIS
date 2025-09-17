import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { OtpModule } from './otp/otp.module';
import { DevModule } from './dev/dev.module';
import { AuthModule } from './auth/auth.module';   // 👈 import Auth
import { AdminModule } from './admin/admin.module'; // 👈 import Admin
import { DoctorModule } from './doctor/doctor.module'; // 👈 import Doctor

@Module({
  imports: [
    MongooseModule.forRoot('mongodb://localhost:27017/KERIS'),
    OtpModule,
    DevModule,
    AuthModule,   // 👈 add here
    AdminModule,
    DoctorModule,  // 👈 add here
  ],
  controllers: [AppController],
  providers: [AppService],
})
export class AppModule {}
