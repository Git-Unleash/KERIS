import {
  Injectable,
  ConflictException,
  NotFoundException,
  BadRequestException,
} from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';
import { Doctor } from './doctor.schema';
import * as bcrypt from 'bcryptjs';
import { CompleteProfileDto } from './dto/complete-profile.dto';

@Injectable()
export class DoctorService {
  constructor(@InjectModel(Doctor.name) private doctorModel: Model<Doctor>) {}

  // ✅ Admin creates doctor (email + password + district)
  async createDoctor(
    email: string,
    password: string,
    district?: string,
  ): Promise<Doctor> {
    const existingDoctor = await this.doctorModel.findOne({ email });
    if (existingDoctor) {
      throw new ConflictException('Doctor with this email already exists');
    }

    const hashedPassword = await bcrypt.hash(password, 10);
    const newDoctor = new this.doctorModel({
      email,
      password: hashedPassword,
      role: 'doctor',
      district,
    });
    return newDoctor.save();
  }

  // ✅ List all doctors (safe fields only)
  async findAll(): Promise<Partial<Doctor>[]> {
    return this.doctorModel
      .find()
      .select('email role district createdAt updatedAt isProfileCompleted')
      .lean()
      .exec();
  }

  // ✅ Validate doctor login
  async validateDoctor(email: string, password: string): Promise<Doctor | null> {
    const doctor = await this.doctorModel.findOne({ email });
    if (!doctor) return null;

    const isMatch = await bcrypt.compare(password, doctor.password);
    if (!isMatch) return null;

    return doctor;
  }

  // ✅ Delete doctor (admin only)
  async deleteDoctor(id: string): Promise<Doctor | null> {
    return this.doctorModel.findByIdAndDelete(id).exec();
  }

  // ✅ Doctor completes profile (first login only)
  async completeProfile(
    doctorId: string,
    dto: CompleteProfileDto,
  ): Promise<Doctor> {
    const doctor = await this.doctorModel.findById(doctorId);
    if (!doctor) throw new NotFoundException('Doctor not found');

    if (doctor.isProfileCompleted) {
      throw new BadRequestException('Profile already completed');
    }

    doctor.fullName = dto.fullName;
    doctor.licenseNumber = dto.licenseNumber;
    doctor.specialization = dto.specialization;
    doctor.hospitalClinic = dto.hospitalClinic;
    doctor.isProfileCompleted = true;

    return doctor.save();
  }

  // ✅ Check profile status
  async checkProfileStatus(doctorId: string): Promise<{ isProfileCompleted: boolean }> {
    const doctor = await this.doctorModel
      .findById(doctorId)
      .select('isProfileCompleted')
      .lean();
    if (!doctor) throw new NotFoundException('Doctor not found');

    return { isProfileCompleted: doctor.isProfileCompleted };
  }
  async findById(id: string) {
  return this.doctorModel.findById(id).select('-password'); // exclude password
}

}
