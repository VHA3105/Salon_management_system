/* eslint-disable prettier/prettier */
import { Module } from '@nestjs/common';
import { AttendanceRequestService } from './attendance_request.service';
import { AttendanceRequestController } from './attendance_request.controller';
import { AttendanceRequestRepository } from './repository/attendance_request.repository';
import { PrismaModule } from 'src/database/prisma.module';

@Module({
  imports: [PrismaModule],
  controllers: [AttendanceRequestController],
  providers: [AttendanceRequestService, AttendanceRequestRepository],
})
export class AttendanceRequestModule { }
