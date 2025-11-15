import { Module } from '@nestjs/common';
import { TreatmentLogsService } from './treatment-logs.service';
import { TreatmentLogsController } from './treatment-logs.controller';
import { PrismaService } from 'src/database/prisma.service';

@Module({
  controllers: [TreatmentLogsController],
  providers: [TreatmentLogsService, PrismaService],
})
export class TreatmentLogsModule { }
