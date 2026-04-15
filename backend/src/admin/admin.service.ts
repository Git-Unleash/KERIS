import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';
import { Admin } from './admin.schema';

@Injectable()
export class AdminService {
  constructor(@InjectModel(Admin.name) private adminModel: Model<Admin>) {}

  async findByEmail(email: string): Promise<Admin | null> {
    return this.adminModel.findOne({ email }).exec();
  }

  async create(email: string, hashedPassword: string): Promise<Admin> {
    const newAdmin = new this.adminModel({ email, password: hashedPassword, role: 'admin' });
    return newAdmin.save();
  }
}
