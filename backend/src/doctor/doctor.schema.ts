import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document } from 'mongoose';

@Schema({ timestamps: true })
export class Doctor extends Document {
  @Prop({ required: true, unique: true })
  email: string;

  @Prop({ required: true })
  password: string; // hashed in service

  @Prop({ default: 'doctor' })
  role: string;

  @Prop()
  district?: string;

  // 👇 Profile completion fields
  @Prop()
  fullName?: string;

  @Prop()
  licenseNumber?: string;

  @Prop()
  specialization?: string;

  @Prop()
  hospitalClinic?: string;

  @Prop({ default: false })
  isProfileCompleted: boolean;
}

export const DoctorSchema = SchemaFactory.createForClass(Doctor);
