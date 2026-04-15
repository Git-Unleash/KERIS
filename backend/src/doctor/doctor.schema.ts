import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document } from 'mongoose';

@Schema({ timestamps: true })
export class Doctor extends Document {
  @Prop({ required: true, unique: true })
  email: string;

  @Prop({ required: true })
  password: string; // will be hashed

  @Prop({ default: 'doctor' })
  role: string;

  @Prop()
  district?: string; // optional extra field
}

export const DoctorSchema = SchemaFactory.createForClass(Doctor);
