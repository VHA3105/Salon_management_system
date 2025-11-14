/* eslint-disable prettier/prettier */
import { Module } from '@nestjs/common';
import { ShiftService } from './shift.service';
import { ShiftController } from './shift.controller';
import { PrismaModule } from 'src/database/prisma.module';
import { ShiftRepository } from './repository/shift.repository';

@Module({
  imports: [PrismaModule],
  controllers: [ShiftController],
  providers: [ShiftService, ShiftRepository],
})
export class ShiftModule { }
