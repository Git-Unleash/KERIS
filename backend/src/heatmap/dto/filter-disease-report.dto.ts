import { IsOptional, IsString } from 'class-validator';

export class FilterDiseaseReportDto {
  @IsOptional()
  @IsString()
  disease?: string;

  @IsOptional()
  @IsString()
  status?: string; // active | cured
}
