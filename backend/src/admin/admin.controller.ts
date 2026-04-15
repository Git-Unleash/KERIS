import {
  Controller,
  Post,
  Body,
  UseGuards,
  Req,
  ForbiddenException,
} from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { RolesGuard } from '../auth/roles.guard';
import { Roles } from '../auth/roles.decorator';
import { DoctorService } from '../doctor/doctor.service';

@Controller('admin')
export class AdminController {
  constructor(private readonly doctorService: DoctorService) {}

  // ✅ Admins can create doctor accounts
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('admin')
  @Post('create-doctor')
  async createDoctor(@Body() body: any, @Req() req: any) {
    const user = req.user;

    if (user.role !== 'admin') {
      throw new ForbiddenException('Only admins can create doctor accounts');
    }

    const doctor = await this.doctorService.createDoctor(
      body.email,
      body.password,
    );

    return {
      email: doctor.email,
      password: body.password, // ⚠️ Only for testing; hide in prod
      role: doctor.role,
    };
  }
}
