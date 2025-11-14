/* eslint-disable prettier/prettier */
import { Module } from '@nestjs/common';
import { LeaveRequestService } from './leave_request.service';
import { LeaveRequestController } from './leave_request.controller';
import { LeaveRequestRepository } from './repository/leave_request.repository';
import { PrismaModule } from '../../database/prisma.module';

@Module({
  imports: [PrismaModule],
  controllers: [LeaveRequestController],
  providers: [LeaveRequestService, LeaveRequestRepository],
})
export class LeaveRequestModule { }
