import { IsNotEmpty } from 'class-validator';

export class CompleteProfileDto {
  @IsNotEmpty()
  fullName: string;

  @IsNotEmpty()
  licenseNumber: string;

  @IsNotEmpty()
  specialization: string;

  @IsNotEmpty()
  hospitalClinic: string;
}
