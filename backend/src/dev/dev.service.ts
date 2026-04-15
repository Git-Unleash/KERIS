import { Injectable, ConflictException } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';
import { Admin } from './schemas/dev.schema';

@Injectable()
export class AdminsService {
  constructor(
    @InjectModel(Admin.name) private readonly adminModel: Model<Admin>,
  ) {}

  async findAll(): Promise<Admin[]> {
    return this.adminModel.find().exec();
  }

  async create(admin: { email: string; password: string; district: string; role?: string }): Promise<Admin> {
    try {
      const newAdmin = new this.adminModel({
        ...admin,
        role: admin.role || 'admin',
      });
      return await newAdmin.save();
    } catch (error) {
      if (error.code === 11000) {
        throw new ConflictException('Email already exists');
      }
      throw error;
    }
  }

  async delete(id: string): Promise<{ success: boolean }> {
    const result = await this.adminModel.findByIdAndDelete(id);
    return { success: !!result };
  }
}
