import { Injectable, BadRequestException, NotFoundException } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';
import { DiseaseReport } from './schemas/disease-report.schema';
import { CreateDiseaseReportDto } from './dto/create-disease-report.dto';
import { FilterDiseaseReportDto } from './dto/filter-disease-report.dto';
import axios from 'axios';

@Injectable()
export class HeatmapService {
  constructor(
    @InjectModel(DiseaseReport.name)
    private diseaseReportModel: Model<DiseaseReport>,
  ) {}

  async addReport(dto: CreateDiseaseReportDto) {
    const { location } = dto;

    const geoRes = await axios.get(
      'https://nominatim.openstreetmap.org/search',
      {
        params: { q: location, format: 'json', limit: 1 },
        headers: { 'User-Agent': 'nestjs-heatmap-app/1.0 (praveensomasundaram2005@gmail.com)' },
      },
    );

    if (!geoRes.data || geoRes.data.length === 0) {
      throw new BadRequestException(`Invalid location: ${location}`);
    }

    const { lat, lon } = geoRes.data[0];

    const newReport = new this.diseaseReportModel({
      ...dto,
      lat: parseFloat(lat),
      lng: parseFloat(lon),
      status: 'active',
    });

    return {
      message: 'Disease report added successfully',
      data: await newReport.save(),
    };
  }

  async getReports(filters: FilterDiseaseReportDto) {
    const query: any = {};
    if (filters.disease) query.disease = filters.disease;
    if (filters.status) query.status = filters.status;

    return this.diseaseReportModel.find(query).exec();
  }

  // ✅ NEW: mark report as cured
  async markAsCured(id: string) {
    const report = await this.diseaseReportModel.findById(id);
    if (!report) {
      throw new NotFoundException(`Disease report with id ${id} not found`);
    }

    report.status = 'cured';
    report.curedAt = new Date();
    await report.save();

    return {
      message: 'Disease report marked as cured and removed from active list',
      data: {
        _id: report._id,
        disease: report.disease,
        location: report.location,
        status: report.status,
        curedAt: report.curedAt,
      },
    };
  }

  // ✅ NEW: statistics endpoint
  async getStatistics() {
    const totalActiveCases = await this.diseaseReportModel.countDocuments({ status: 'active' });
    const totalCuredCases = await this.diseaseReportModel.countDocuments({ status: 'cured' });
    const totalLocations = (await this.diseaseReportModel.distinct('location')).length;
    const diseaseTypes = (await this.diseaseReportModel.distinct('disease')).length;

    const result = await this.diseaseReportModel.aggregate([
      { $group: { _id: '$disease', count: { $sum: 1 } } },
    ]);

    const casesByDisease = result.reduce((acc, cur) => {
      acc[cur._id] = cur.count;
      return acc;
    }, {});

    return {
      totalActiveCases,
      totalCuredCases,
      totalLocations,
      diseaseTypes,
      casesByDisease,
    };
  }
}
