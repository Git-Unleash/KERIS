// dto/create-visit.dto.ts
import {
  IsString,
  IsNotEmpty,
  IsOptional,
  IsArray,
  ValidateNested,
  IsObject,
  IsNumber,
} from 'class-validator';
import { Type } from 'class-transformer';

class DoctorDto {
  @IsString() doctorId: string;
  @IsString() fullName: string;
  @IsOptional() @IsString() licenseNumber?: string;
  @IsOptional() @IsString() specialization?: string;
  @IsOptional() @IsString() hospital?: string;
  @IsOptional() @IsString() district?: string;
}

class SoapDto {
  @IsOptional() @IsString() chiefComplaint?: string;
  @IsOptional() @IsString() historyOfPresentIllness?: string;
  @IsOptional() @IsString() painScale?: string;
  @IsOptional() @IsString() reviewOfSystems?: string;
}

class VitalsDto {
  @IsOptional() @IsString() bloodPressure?: string;
  @IsOptional() @IsNumber() heartRate?: number;
  @IsOptional() @IsString() temperature?: string;
  @IsOptional() @IsNumber() respiratoryRate?: number;
  @IsOptional() @IsNumber() oxygenSaturation?: number;
  @IsOptional() @IsString() weight?: string;
}

class MedicationDto {
  @IsString() name: string;
  @IsString() instructions: string;
  @IsObject()
  frequency: {
    morning: number;
    afternoon: number;
    night: number;
  };
}

class DocumentDto {
  @IsString() fileId: string;
  @IsString() category: string;
  @IsString() fileName: string;
  @IsString() originalName: string;
  @IsString() fileSize: string;
  @IsString() mimeType: string;
  @IsString() url: string;
}

export class CreateVisitDto {
  @IsString() @IsNotEmpty()
  patientId: string;

  @IsString() @IsNotEmpty()
  patientName: string;

  @ValidateNested() @Type(() => DoctorDto)
  doctor: DoctorDto;

  @IsString() visitDate: string;
  @IsString() visitTime: string;
  @IsString() visitType: string;

  @ValidateNested() @Type(() => SoapDto)
  soap: SoapDto;

  @ValidateNested() @Type(() => VitalsDto)
  vitals: VitalsDto;

  @IsOptional() @IsString() diagnosis?: string;
  @IsOptional() @IsString() treatmentPlan?: string;

  @IsArray() @ValidateNested({ each: true }) @Type(() => MedicationDto)
  medications: MedicationDto[];

  @IsArray() @ValidateNested({ each: true }) @Type(() => DocumentDto)
  documents: DocumentDto[];
}
