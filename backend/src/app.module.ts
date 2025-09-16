import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose'; // <- make sure to import this
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { OtpModule } from './otp/otp.module';
import { DevModule } from './dev/dev.module';


@Module({
  imports: [
    MongooseModule.forRoot('mongodb://localhost:27017/KERIS'),
    OtpModule,
    DevModule,
    DevModule,
  ],
  controllers: [AppController],
  providers: [AppService],
})
export class AppModule {}
