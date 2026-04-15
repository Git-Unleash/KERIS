import { 
  IsString, 
  IsNotEmpty, 
  IsOptional, 
  IsBoolean, 
  IsNumber 
} from 'class-validator';
import { Type } from 'class-transformer';

export class CreatePatientDto {
  @IsString()
  @IsNotEmpty()
  fullName: string;

  @IsOptional()
  @Type(() => Number)   // 👈 converts "23" → 23 automatically
  @IsNumber()
  age?: number;

  @IsOptional()
  @Type(() => Date)     // 👈 auto-casts "2002-06-10" → Date
  dob?: Date;

  @IsString()
  @IsNotEmpty()
  gender: string;

  @IsString()
  @IsNotEmpty()
  phone: string;

  @IsString()
  @IsOptional()
  address?: string;

  @IsString()
  @IsOptional()
  language?: string;

  @IsString()
  @IsOptional()
  bloodGroup?: string;

  @IsString()
  @IsOptional()
  height?: string;

  @IsString()
  @IsOptional()
  weight?: string;

  @IsString()
  @IsOptional()
  allergies?: string;

  @IsString()
  @IsOptional()
  medications?: string;

  @IsString()
  @IsOptional()
  complaint?: string;

  @IsString()
  @IsOptional()
  symptoms?: string;

  @IsString()
  @IsOptional()
  emergencyName?: string;

  @IsString()
  @IsOptional()
  emergencyPhone?: string;

  @IsOptional()
  @Type(() => Boolean)   // 👈 converts "true"/"false" strings to boolean
  @IsBoolean()
  consent1?: boolean;

  @IsOptional()
  @Type(() => Boolean)   // 👈 same for consent2
  @IsBoolean()
  consent2?: boolean;
}
