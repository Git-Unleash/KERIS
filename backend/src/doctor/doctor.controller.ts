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
import { CompleteProfileDto } from './dto/complete-profile.dto';

@Controller('doctors')
export class DoctorController {
  constructor(private readonly doctorService: DoctorService) {}

  // ✅ Admin creates doctor account (email, password, district)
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

  // ✅ Doctor completes profile
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('doctor')
  @Post('complete-profile')
  async completeProfile(@Req() req: any, @Body() body: CompleteProfileDto) {
    return this.doctorService.completeProfile(req.user.sub, body);
  }

  // ✅ Check profile status
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('doctor')
  @Get('profile-status')
  async checkProfileStatus(@Req() req: any) {
    return this.doctorService.checkProfileStatus(req.user.sub);
  }

  // ✅ Doctor self-profile (fetch full info from DB)
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('doctor')
  @Get('profile')
  async getProfile(@Req() req: any) {
    return this.doctorService.findById(req.user.sub);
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

  // ✅ Universal: logged-in doctor fetch their own profile
  @UseGuards(JwtAuthGuard)
  @Get('me')
  async getMyProfile(@Req() req: any) {
    return this.doctorService.findById(req.user.sub);
  }
}
