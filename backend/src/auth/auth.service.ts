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

  // ✅ Generic validator (admin or doctor)
  async validateUser(email: string, password: string): Promise<any> {
    const user =
      (await this.adminModel.findOne({ email })) ||
      (await this.doctorModel.findOne({ email }));

    if (!user) return null;

    // 🔑 Check password
    let isMatch = false;
    if (user.password && user.password.startsWith('$2')) {
      isMatch = await bcrypt.compare(password, user.password);
    } else {
      isMatch = user.password === password; // for un-hashed seeded admins
    }

    if (!isMatch) return null;

    const { password: _, ...result } = user.toObject();
    return result;
  }

  // ✅ Generate JWT
  async generateToken(user: any) {
    const payload = { sub: user._id, email: user.email, role: user.role };
    return {
      access_token: this.jwtService.sign(payload),
    };
  }

  // ✅ Unified login (admin + doctor)
  async login(email: string, password: string) {
    const user = await this.validateUser(email, password);
    if (!user) {
      throw new UnauthorizedException('Invalid credentials');
    }

    const token = await this.generateToken(user);

    // 👨‍⚕️ Doctor response with extra fields
    if (user.role === 'doctor') {
      return {
        email: user.email,
        role: user.role,
        district: user.district,
        isProfileCompleted: user.isProfileCompleted,
        access_token: token.access_token,
      };
    }

    // 👨‍💼 Admin response
    return {
      email: user.email,
      role: user.role,
      access_token: token.access_token,
    };
  }
}
