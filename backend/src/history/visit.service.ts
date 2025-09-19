// history/visit.service.ts
import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';
import { Visit, VisitDocument } from './schemas/visit.schema';
import { CreateVisitDto } from './dto/create-visit.dto';

@Injectable()
export class VisitService {
  constructor(
    @InjectModel(Visit.name) private visitModel: Model<VisitDocument>,
  ) {}

  async createVisit(createVisitDto: CreateVisitDto): Promise<Visit> {
    const newVisit = new this.visitModel(createVisitDto);
    return newVisit.save();
  }

  async getPatientVisits(patientId: string): Promise<Visit[]> {
    return this.visitModel.find({ patientId }).sort({ createdAt: -1 }).exec();
  }

  async getDoctorRecentVisits(doctorId: string, hours: number = 10): Promise<Visit[]> {
    const since = new Date();
    since.setHours(since.getHours() - hours);

    return this.visitModel.find({
      'doctor.doctorId': doctorId,
      createdAt: { $gte: since },
    })
      .sort({ createdAt: -1 })
      .exec();
  }
}
