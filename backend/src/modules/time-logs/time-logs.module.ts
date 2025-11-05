/* eslint-disable prettier/prettier */
import { Module } from '@nestjs/common';
import { TimeLogsService } from './time-logs.service';
import { TimeLogsController } from './time-logs.controller';
import { TimeLogRepository } from './repository/time-log.repository';
import { ShiftRepository } from '../shift/repository/shift.repository';
import { PrismaModule } from 'src/database/prisma.module';

@Module({
  imports: [PrismaModule],
  controllers: [TimeLogsController],
  providers: [TimeLogsService, TimeLogRepository, ShiftRepository],
})
export class TimeLogsModule { }
