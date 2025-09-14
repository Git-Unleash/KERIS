import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose'; // <- make sure to import this
import { AppController } from './app.controller';
import { AppService } from './app.service';


@Module({
  imports: [
    MongooseModule.forRoot('mongodb://localhost:27017/KERIS'),
  ],
  controllers: [AppController],
  providers: [AppService],
})
export class AppModule {}
