import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document } from 'mongoose';

export type HistoryDocument = History & Document;

@Schema({ timestamps: true }) // Automatically adds createdAt and updatedAt fields
export class History {
  @Prop({ required: true })
  userId: string;

  @Prop({ required: true })
  fromLang: string;

  @Prop({ required: true })
  toLang: string;

  @Prop({ required: true })
  originalText: string;

  @Prop({ required: true })
  translatedText: string;
}

export const HistorySchema = SchemaFactory.createForClass(History);