import {
  Controller,
  Post,
  Body,
  Get,
  Req,
  UseGuards,
  UnauthorizedException,
  Delete,
  Param,
} from '@nestjs/common';
import { DoctorService } from './doctor.service';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { RolesGuard } from '../auth/roles.guard';
import { Roles } from '../auth/roles.decorator';

@Controller('doctors')
export class DoctorController {
  constructor(private readonly doctorService: DoctorService) {}

  // ✅ Admin can create doctor
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('admin')
  @Post('create')
  async createDoctor(
    @Body() body: { email: string; password: string; district?: string },
  ) {
    return this.doctorService.createDoctor(
      body.email,
      body.password,
      body.district,
    );
  }

  // ✅ Public login (no guard)
  @Post('login')
  async loginDoctor(@Body() body: { email: string; password: string }) {
    const doctor = await this.doctorService.validateDoctor(
      body.email,
      body.password,
    );
    if (!doctor) {
      throw new UnauthorizedException('Invalid email or password');
    }

    return {
      message: 'Login successful',
      doctor: {
        id: doctor._id,
        email: doctor.email,
        role: doctor.role,
        district: doctor.district,
      },
    };
  }

  // ✅ Doctor self-profile
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('doctor')
  @Get('profile')
  getProfile(@Req() req: any) {
    return {
      email: req.user.email,
      role: req.user.role,
      district: req.user.district,
    };
  }

  // ✅ Admin can fetch all doctors
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('admin')
  @Get()
  async getAllDoctors() {
    return this.doctorService.findAll();
  }

  // ✅ Admin can delete a doctor
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('admin')
  @Delete(':id')
  async deleteDoctor(@Param('id') id: string) {
    return this.doctorService.deleteDoctor(id);
  }
}
