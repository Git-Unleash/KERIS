import { Module } from '@nestjs/common';
import { AdminsService } from './dev.service';
import { AdminsController } from './dev.controller';

@Module({
  controllers: [AdminsController],
  providers: [AdminsService],
})
export class DevModule {}
