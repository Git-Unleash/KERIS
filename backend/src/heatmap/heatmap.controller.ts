import { Body, Controller, Get, Post, Patch, Param, Query } from '@nestjs/common';
import { HeatmapService } from './heatmap.service';
import { CreateDiseaseReportDto } from './dto/create-disease-report.dto';
import { FilterDiseaseReportDto } from './dto/filter-disease-report.dto';

@Controller('disease-reports')
export class HeatmapController {
  constructor(private readonly heatmapService: HeatmapService) {}

  @Post()
  async addReport(@Body() dto: CreateDiseaseReportDto) {
    return this.heatmapService.addReport(dto);
  }

  @Get()
  async getReports(@Query() filters: FilterDiseaseReportDto) {
    return this.heatmapService.getReports(filters);
  }

  @Patch(':id/mark-cured')
  async markAsCured(@Param('id') id: string) {
    return this.heatmapService.markAsCured(id);
  }

  @Get('stats')
  async getStats() {
    return this.heatmapService.getStatistics();
  }
}
