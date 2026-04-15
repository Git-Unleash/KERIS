import {
  Injectable,
  NotFoundException,
  BadRequestException,
} from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';
import { Patient, PatientDocument } from './patient.schema';
import { Twilio } from 'twilio';

@Injectable()
export class PatientService {
  private twilioClient: Twilio;
  private otpStore: Map<string, string> = new Map();

  constructor(
    @InjectModel(Patient.name) private patientModel: Model<PatientDocument>,
  ) {
    this.twilioClient = new Twilio(
      process.env.TWILIO_ACCOUNT_SID,
      process.env.TWILIO_AUTH_TOKEN,
    );
  }

  // ---------------- CREATE PATIENT WITH FILES ----------------
  async createWithFiles(
  data: any,
  files: Express.Multer.File[],
): Promise<any> {
  // 🔒 Strict duplicate phone check
  const existing = await this.patientModel.findOne({ phone: data.phone });
  if (existing) {
    throw new BadRequestException(
      `Patient with phone ${data.phone} already exists`,
    );
  }

  // 🆔 Generate unique Health ID
  const randomId = Math.floor(1000 + Math.random() * 9000);
  const year = new Date().getFullYear();
  data.healthId = `KL-MIG-${year}-${randomId}`;

  // 📅 Convert DOB string -> Date
  if (data.dob) {
    data.dob = new Date(data.dob);
  }

  // 🏥 Set last visit to current date
  data.lastVisit = new Date();

  // 📂 Handle uploaded files
  data.fileUrls = [];
  if (files && files.length > 0) {
    data.fileUrls = files.map((file) => `/uploads/${file.filename}`);
  }

  // 💾 Save new patient
  const patient = new this.patientModel(data);
  const saved = await patient.save();
  return saved.toObject();
}

// ---------------- FIND ONE ----------------
async findById(id: string): Promise<any> {
  const patient = await this.patientModel.findById(id);
  if (!patient) {
    throw new NotFoundException('Patient not found');
  }
  return patient.toObject();
}

  // ---------------- UPDATE (supports form-data + files) ----------------
async update(
  id: string,
  data: any,
  files?: Express.Multer.File[],
): Promise<any> {
  const patient = await this.patientModel.findById(id);
  if (!patient) throw new NotFoundException('Patient not found');

  // ❌ Prevent updating sensitive fields
  delete data._id;
  delete data.healthId;
  delete data.createdAt;
  delete data.updatedAt;

  // 🔒 Prevent duplicate phone if updating
  if (data.phone && data.phone !== patient.phone) {
    const existing = await this.patientModel.findOne({ phone: data.phone });
    if (existing) {
      throw new BadRequestException(
        `Patient with phone ${data.phone} already exists`,
      );
    }
  }

  // 📅 Convert dob if provided
  if (data.dob) data.dob = new Date(data.dob);

  // 🔄 Convert age + booleans properly
  if (data.age) data.age = Number(data.age);
  if (data.consent1 !== undefined)
    data.consent1 = data.consent1 === 'true' || data.consent1 === true;
  if (data.consent2 !== undefined)
    data.consent2 = data.consent2 === 'true' || data.consent2 === true;

  // 🏥 Always refresh lastVisit when updating
  data.lastVisit = new Date();

  // 📂 Handle new file uploads
  if (files && files.length > 0) {
    const fileUrls = files.map((file) => `/uploads/${file.filename}`);
    data.fileUrls = [...(patient.fileUrls || []), ...fileUrls];
  } else {
    data.fileUrls = patient.fileUrls; // keep old ones if no new files
  }

  // ✅ Merge updated data into patient
  Object.assign(patient, data);

  const updated = await patient.save();
  return updated.toObject();
}


  // ---------------- OTP METHODS ----------------
async sendOtp(phone: string): Promise<{ message: string }> {
  if (!phone) throw new BadRequestException('Phone number is required');

  // Generate OTP (random 6-digit)
  const otp = Math.floor(100000 + Math.random() * 900000).toString();

  // Save OTP temporarily in memory
  this.otpStore.set(phone, otp);

  try {
    // Try sending real OTP with Twilio
    await this.twilioClient.messages.create({
      body: `Your verification code is ${otp}`,
      from: process.env.TWILIO_PHONE_NUMBER,
      to: phone,
    });

    return { message: 'OTP sent successfully' };
  } catch (error) {
    console.error('Twilio Error:', error);

    // If Twilio fails, still allow using 111111 for testing
    return { message: 'Failed to send OTP via Twilio. Use 111111 for testing.' };
  }
}

async verifyOtp(phone: string, otp: string): Promise<{ verified: boolean }> {
  // ✅ Universal bypass for testing
  if (otp === '111111') {
    return { verified: true };
  }

  const storedOtp = this.otpStore.get(phone);
  if (!storedOtp) throw new BadRequestException('No OTP found for this phone');
  if (storedOtp !== otp) throw new BadRequestException('Invalid OTP');

  // Clear OTP once verified
  this.otpStore.delete(phone);

  return { verified: true };
}

// ---------------- FIND ALL PATIENTS ----------------
async findAll(): Promise<any[]> {
  const patients = await this.patientModel.find().lean(); // lean() returns plain objects
  return patients;
}

}
