import { 
  IsString, 
  IsNotEmpty, 
  IsOptional, 
  IsBoolean, 
  IsNumber 
} from 'class-validator';
import { Type } from 'class-transformer';
import { IsNumberString, Length } from 'class-validator';

export class CreatePatientDto {
  @IsString()
  @IsNotEmpty()
  fullName: string;

  @IsOptional()
  @Type(() => Number)
  @IsNumber()
  age?: number;

  @IsOptional()
  @Type(() => Date)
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
  @Type(() => Boolean)
  @IsBoolean()
  consent1?: boolean;

  @IsOptional()
  @Type(() => Boolean)
  @IsBoolean()
  consent2?: boolean;

  // ✅ New required fields
  @IsString()
  @IsNotEmpty()
  occupation: string;

  @IsString()
  @IsNotEmpty()
  homeState: string;

  @IsString()
  @IsNotEmpty()
  habits: string;   // e.g., Smoking, Alcohol, Both, None

  @IsString()
  @IsNotEmpty()
  workEnvironmentType: string; // e.g., Factory, Field, Office

  // ✅ New family history fields (optional)
  @IsString()
  @IsOptional()
  familyHistoryDiabetes?: string;

  @IsString()
  @IsOptional()
  familyHistoryHeartDisease?: string;

  @IsString()
  @IsOptional()
  familyHistoryHypertension?: string;

  @IsString()
  @IsOptional()
  familyHistoryAllergies?: string;

  @IsString()
  @IsOptional()
  familyHistoryChronicConditions?: string;

   @IsNumberString()
  @Length(12, 12, { message: 'Aadhaar number must be exactly 12 digits' })
  @IsOptional()
  aadhaar?: string;
}
