import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';
import { HeatmapController } from './heatmap.controller';
import { HeatmapService } from './heatmap.service';
import { DiseaseReport, DiseaseReportSchema } from './schemas/disease-report.schema';

@Module({
  imports: [
    MongooseModule.forFeature([
      { name: DiseaseReport.name, schema: DiseaseReportSchema },
    ]),
  ],
  controllers: [HeatmapController],
  providers: [HeatmapService],
})
export class HeatmapModule {}
