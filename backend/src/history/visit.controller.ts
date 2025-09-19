// history/visit.controller.ts
import { Controller, Post, Get, Body, Param, Query } from '@nestjs/common';
import { VisitService } from './visit.service';
import { CreateVisitDto } from './dto/create-visit.dto';

@Controller('visits')
export class VisitController {
  constructor(private readonly visitService: VisitService) {}

  @Post()
  async createVisit(@Body() createVisitDto: CreateVisitDto) {
    return this.visitService.createVisit(createVisitDto);
  }

  @Get('patient/:patientId')
  async getPatientVisits(@Param('patientId') patientId: string) {
    return this.visitService.getPatientVisits(patientId);
  }

  @Get('doctor/:doctorId/recent')
  async getDoctorRecentVisits(
    @Param('doctorId') doctorId: string,
    @Query('hours') hours?: string,
  ) {
    return this.visitService.getDoctorRecentVisits(
      doctorId,
      hours ? Number(hours) : 10,
    );
  }
}
