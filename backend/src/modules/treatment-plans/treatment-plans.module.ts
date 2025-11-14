/* eslint-disable prettier/prettier */
import { Module } from '@nestjs/common';
import { TreatmentPlansService } from './treatment-plans.service';
import { TreatmentPlansController } from './treatment-plans.controller';
import { PrismaService } from 'src/database/prisma.service';
import { ServicesRepository } from '../services/repository/service.repository';
import { CustomerRepository } from '../customers/repository/customer.repository';

@Module({
  controllers: [TreatmentPlansController],
  providers: [TreatmentPlansService, CustomerRepository, ServicesRepository, PrismaService],
})
export class TreatmentPlansModule { }
