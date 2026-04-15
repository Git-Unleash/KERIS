import { Injectable, ConflictException } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';
import { Doctor } from './doctor.schema';
import * as bcrypt from 'bcryptjs';

@Injectable()
export class DoctorService {
  constructor(@InjectModel(Doctor.name) private doctorModel: Model<Doctor>) {}

  async createDoctor(email: string, password: string, district?: string): Promise<Doctor> {
    // 🔎 Prevent duplicate emails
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

  async findAll(): Promise<Partial<Doctor>[]> {
    return this.doctorModel
      .find()
      .select('email role district createdAt updatedAt') // ✅ only safe fields
      .lean()
      .exec();
  }
  async validateDoctor(email: string, password: string): Promise<Doctor | null> {
  const doctor = await this.doctorModel.findOne({ email });
  if (!doctor) return null;

  const isMatch = await bcrypt.compare(password, doctor.password);
  if (!isMatch) return null;

  return doctor;
}
async deleteDoctor(id: string): Promise<Doctor | null> {
  return this.doctorModel.findByIdAndDelete(id).exec();
}


}
