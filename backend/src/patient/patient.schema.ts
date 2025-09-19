// src/patients/schemas/patient.schema.ts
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

  @Prop({ default: '' })
  address: string;

  @Prop({ default: '' })
  language: string;

  @Prop({ default: '' })
  bloodGroup: string;

  @Prop({ default: '' })
  height: string;

  @Prop({ default: '' })
  weight: string;

  @Prop({ default: '' })
  allergies: string;

  @Prop({ default: '' })
  medications: string;

  @Prop({ default: '' })
  complaint: string;

  @Prop({ default: '' })
  symptoms: string;

  @Prop({ default: '' })
  emergencyName: string;

  @Prop({ default: '' })
  emergencyPhone: string;

  @Prop({ default: true })
  consent1: boolean;

  @Prop({ default: true })
  consent2: boolean;

  @Prop({ type: [String], default: [] })
  fileUrls: string[];

  @Prop({ default: 'Stable' })
  status: string;

  @Prop()
  lastVisit: Date;

  @Prop({ unique: true })
  healthId: string;

  // Required business fields
  @Prop({ required: true })
  occupation: string;

  @Prop({ required: true })
  homeState: string;

  @Prop({ required: true })
  habits: string;

  @Prop({ required: true })
  workEnvironmentType: string;

  // Family history with defaults so keys always present
  @Prop({ default: '' })
  familyHistoryDiabetes: string;

  @Prop({ default: '' })
  familyHistoryHeartDisease: string;

  @Prop({ default: '' })
  familyHistoryHypertension: string;

  @Prop({ default: '' })
  familyHistoryAllergies: string;

  @Prop({ default: '' })
  familyHistoryChronicConditions: string;

  @Prop({ unique: true, sparse: true })
  aadhaar: string;
}

export const PatientSchema = SchemaFactory.createForClass(Patient);
