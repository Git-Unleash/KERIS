import { Injectable, UnauthorizedException } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';
import { JwtService } from '@nestjs/jwt';
import { Admin } from '../admin/admin.schema';
import { Doctor } from '../doctor/doctor.schema';
import * as bcrypt from 'bcryptjs';

@Injectable()
export class AuthService {
  constructor(
    @InjectModel(Admin.name) private adminModel: Model<Admin>,
    @InjectModel(Doctor.name) private doctorModel: Model<Doctor>,
    private jwtService: JwtService,
  ) {}

  // ✅ Generic user validator (works for both Admin and Doctor)
  async validateUser(email: string, password: string): Promise<any> {
    // 1. Find admin or doctor
    const user =
      (await this.adminModel.findOne({ email })) ||
      (await this.doctorModel.findOne({ email }));

    if (!user) {
      return null;
    }

    // 2. Check password
    let isMatch = false;

    // If password looks hashed → use bcrypt
    if (user.password && user.password.startsWith('$2')) {
      isMatch = await bcrypt.compare(password, user.password);
    } else {
      // fallback: compare plain text (for old seeded admins)
      isMatch = user.password === password;
    }

    if (!isMatch) {
      return null;
    }

    // 3. Return user without password
    const { password: _, ...result } = user.toObject();
    return result;
  }

  // ✅ Login method
  async login(email: string, password: string) {
    const user = await this.validateUser(email, password);
    if (!user) {
      throw new UnauthorizedException('Invalid credentials');
    }

    const payload = { sub: user._id, email: user.email, role: user.role };
    return {
      email: user.email,
      role: user.role,
      access_token: this.jwtService.sign(payload),
    };
  }
}
