import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document } from 'mongoose';

@Schema({ timestamps: true })
export class DiseaseReport extends Document {
  @Prop({ required: true })
  disease: string;

  @Prop({ required: true })
  location: string;

  @Prop({ required: true })
  lat: number;

  @Prop({ required: true })
  lng: number;

  @Prop({ required: true })
  phoneNumber: string;

  @Prop()
  homeAddress: string;

  @Prop({ default: 'active' })
  status: string;

@Prop()
curedAt?: Date;

}

export const DiseaseReportSchema = SchemaFactory.createForClass(DiseaseReport);
