import {
  Controller,
  Post,
  Get,
  Put,
  Param,
  Body,
  UploadedFiles,
  UseInterceptors,
} from '@nestjs/common';
import { PatientService } from './patient.service';
import { AnyFilesInterceptor } from '@nestjs/platform-express';
import { diskStorage } from 'multer';
import { CreatePatientDto } from './create-patient.dto';
import { UpdatePatientDto } from './update-patient.dto';

@Controller('patients')
export class PatientController {
  constructor(private readonly patientService: PatientService) {}

  // ---------------- OTP Endpoints ----------------
  @Post('send-otp')
  async sendOtp(@Body('phone') phone: string) {
    return this.patientService.sendOtp(phone);
  }

  @Post('verify-otp')
  async verifyOtp(@Body() body: { phone: string; otp: string }) {
    return this.patientService.verifyOtp(body.phone, body.otp);
  }

  // ---------------- Create Patient with Files ----------------
  @Post()
  @UseInterceptors(
    AnyFilesInterceptor({
      storage: diskStorage({
        destination: './uploads',
        filename: (req, file, cb) => {
          const uniqueName = `${Date.now()}-${file.originalname}`;
          cb(null, uniqueName);
        },
      }),
    }),
  )
  async create(
    @Body() body: CreatePatientDto,
    @UploadedFiles() files: Express.Multer.File[],
  ) {
    return this.patientService.createWithFiles(body, files);
  }

  // ---------------- Get One Patient ----------------
  @Get(':id')
  async getOne(@Param('id') id: string) {
    return this.patientService.findById(id);
  }

  // ---------------- Update Patient with Files ----------------
  @Put(':id')
  @UseInterceptors(
    AnyFilesInterceptor({
      storage: diskStorage({
        destination: './uploads',
        filename: (req, file, cb) => {
          const uniqueName = `${Date.now()}-${file.originalname}`;
          cb(null, uniqueName);
        },
      }),
    }),
  )
  async update(
    @Param('id') id: string,
    @Body() body: UpdatePatientDto,
    @UploadedFiles() files: Express.Multer.File[],
  ) {
    return this.patientService.update(id, body, files);
  }
  @Get()
async getAll() {
  return this.patientService.findAll();
}

}
