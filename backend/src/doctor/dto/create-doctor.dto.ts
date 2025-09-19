import { IsEmail, IsNotEmpty, MinLength } from 'class-validator';

export class CreateDoctorDto {
  @IsEmail()
  email: string;

  @MinLength(5)
  password: string;

  @IsNotEmpty()
  district: string;
}
