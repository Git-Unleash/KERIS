import { Controller, Get, Post, Delete, Body, Param } from '@nestjs/common';
import { AdminsService } from './dev.service';

@Controller('admins')
export class AdminsController {
  constructor(private readonly adminsService: AdminsService) {}

  @Get()
  getAllAdmins() {
    return this.adminsService.findAll();
  }

  @Post()
  createAdmin(
    @Body() body: { email: string; password: string; district: string; role?: string },
  ) {
    return this.adminsService.create(body);
  }

  @Delete(':id')
  deleteAdmin(@Param('id') id: string) {
    return this.adminsService.delete(id);
  }
}
