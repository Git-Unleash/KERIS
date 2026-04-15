import { IsString, IsNotEmpty, IsOptional } from 'class-validator';

export class CreateDiseaseReportDto {
  @IsString()
  @IsNotEmpty()
  disease: string;

  @IsString()
  @IsNotEmpty()
  location: string;

  @IsString()
  @IsNotEmpty()
  phoneNumber: string;

  @IsString()
  @IsOptional()
  homeAddress?: string;
}
