// visit.schema.ts
import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document } from 'mongoose';

export type VisitDocument = Visit & Document;

@Schema({ timestamps: true })
export class Visit {
  @Prop({ required: true })
  patientId: string;

  @Prop({ required: true })
  patientName: string;

  @Prop({
    type: {
      doctorId: { type: String, required: true },
      fullName: { type: String, required: true },
      licenseNumber: { type: String },
      specialization: { type: String },
      hospital: { type: String },
      district: { type: String }
    },
    required: true,
  })
  doctor: {
    doctorId: string;
    fullName: string;
    licenseNumber?: string;
    specialization?: string;
    hospital?: string;
    district?: string;
  };

  @Prop({ required: true })
  visitDate: string; // YYYY-MM-DD

  @Prop({ required: true })
  visitTime: string; // HH:mm

  @Prop({ required: true })
  visitType: string; // e.g. "Follow-up" | "Initial" | "Emergency"

  @Prop({
    type: {
      chiefComplaint: String,
      historyOfPresentIllness: String,
      painScale: String,
      reviewOfSystems: String,
    },
    default: {},
  })
  soap: {
    chiefComplaint?: string;
    historyOfPresentIllness?: string;
    painScale?: string;
    reviewOfSystems?: string;
  };

  @Prop({
    type: {
      bloodPressure: String,
      heartRate: Number,
      temperature: String,
      respiratoryRate: Number,
      oxygenSaturation: Number,
      weight: String,
    },
    default: {},
  })
  vitals: {
    bloodPressure?: string;
    heartRate?: number;
    temperature?: string;
    respiratoryRate?: number;
    oxygenSaturation?: number;
    weight?: string;
  };

  @Prop()
  diagnosis: string;

  @Prop()
  treatmentPlan: string;

  @Prop({
    type: [
      {
        name: String,
        instructions: String,
        frequency: {
          morning: Number,
          afternoon: Number,
          night: Number,
        },
      },
    ],
    default: [],
  })
  medications: {
    name: string;
    instructions: string;
    frequency: { morning: number; afternoon: number; night: number };
  }[];

  @Prop({
    type: [
      {
        fileId: String,
        category: String,
        fileName: String,
        originalName: String,
        fileSize: String,
        mimeType: String,
        url: String,
      },
    ],
    default: [],
  })
  documents: {
    fileId: string;
    category: string;
    fileName: string;
    originalName: string;
    fileSize: string;
    mimeType: string;
    url: string;
  }[];

  @Prop({ default: 'completed' })
  status: string;
}

export const VisitSchema = SchemaFactory.createForClass(Visit);
