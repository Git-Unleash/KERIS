import { Injectable } from '@nestjs/common';
import * as fs from 'fs';
import * as path from 'path';
import { Twilio } from 'twilio';

@Injectable()
export class OtpService {
  private otps: Map<string, string> = new Map();
  private client: Twilio;

  constructor() {
    this.client = new Twilio(
      process.env.TWILIO_ACCOUNT_SID,
      process.env.TWILIO_AUTH_TOKEN,
    );
  }

  private loadAadharDB(): Record<string, string> {
    const filePath = path.join(__dirname, '..', '..', 'aadhar_db.txt');
    const data = fs.readFileSync(filePath, 'utf-8');
    const lines = data.split('\n').map(line => line.trim()).filter(Boolean);

    const db: Record<string, string> = {};
    for (const line of lines) {
      const [aadhaar, phone] = line.split(',');
      db[aadhaar] = phone;
    }
    return db;
  }

  async sendOtp(aadhaar: string) {
    const db = this.loadAadharDB();
    if (!db[aadhaar]) {
      return { success: false, message: 'Aadhaar not found' };
    }

    const otp = Math.floor(100000 + Math.random() * 900000).toString();
    this.otps.set(aadhaar, otp);

    try {
      await this.client.messages.create({
        body: `Your OTP is ${otp}`,
        from: process.env.TWILIO_PHONE_NUMBER,
        to: db[aadhaar], // e.g. +9198xxxxxx
      });
      return { success: true, message: 'OTP sent via SMS' };
    } catch (error) {
      console.error('Twilio Error:', error);
      return { success: false, message: 'Failed to send OTP' };
    }
  }

  verifyOtp(aadhaar: string, otp: string) {
    const storedOtp = this.otps.get(aadhaar);
    if (storedOtp && storedOtp === otp) {
      this.otps.delete(aadhaar);
      return { success: true, message: 'OTP verified ✅' };
    }
    return { success: false, message: 'Invalid OTP ❌' };
  }
}
