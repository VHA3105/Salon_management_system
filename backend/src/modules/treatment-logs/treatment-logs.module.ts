import { Module } from '@nestjs/common';
import { TreatmentLogsService } from './treatment-logs.service';
import { TreatmentLogsController } from './treatment-logs.controller';

@Module({
  controllers: [TreatmentLogsController],
  providers: [TreatmentLogsService],
})
export class TreatmentLogsModule {}
