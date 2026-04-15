import { Controller, Post, Body } from '@nestjs/common';
import { OtpService } from './otp.service';

@Controller('otp')
export class OtpController {
  constructor(private readonly otpService: OtpService) {}

  @Post('send')
  sendOtp(@Body('aadhaar') aadhaar: string) {
    return this.otpService.sendOtp(aadhaar);
  }

  @Post('verify')
  verifyOtp(@Body('aadhaar') aadhaar: string, @Body('otp') otp: string) {
    return this.otpService.verifyOtp(aadhaar, otp);
  }
}
