import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';
import { Admin, AdminSchema } from './schemas/dev.schema';
import { AdminsService } from './dev.service';
import { AdminsController } from './dev.controller';

@Module({
  imports: [
    MongooseModule.forFeature([{ name: Admin.name, schema: AdminSchema }]), // 👈 important
  ],
  controllers: [AdminsController],
  providers: [AdminsService],
})
export class DevModule {}
