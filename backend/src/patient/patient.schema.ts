import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document } from 'mongoose';

export type PatientDocument = Patient & Document;

@Schema({ timestamps: true })
export class Patient {
  @Prop({ required: true })
  fullName: string;

  @Prop()
  age: number;

  @Prop()
  dob: Date;

  @Prop({ required: true })
  gender: string;

  @Prop({ required: true, unique: true })
  phone: string;

  @Prop()
  address: string;

  @Prop()
  language: string;

  @Prop()
  bloodGroup: string;

  @Prop()
  height: string;

  @Prop()
  weight: string;

  @Prop()
  allergies: string;

  @Prop()
  medications: string;

  @Prop()
  complaint: string;

  @Prop()
  symptoms: string;

  @Prop()
  emergencyName: string;

  @Prop()
  emergencyPhone: string;

  @Prop({ default: true })
  consent1: boolean;

  @Prop({ default: true })
  consent2: boolean;

  @Prop([String])
  fileUrls: string[];

  @Prop({ default: 'Stable' })
  status: string;

  @Prop()
  lastVisit: Date;

  @Prop({ unique: true })
  healthId: string; // KL-MIG-2024-XXX
}

export const PatientSchema = SchemaFactory.createForClass(Patient);
