/* eslint-disable prettier/prettier */
import { Injectable } from '@nestjs/common';
import { CreateTreatmentPlanDto } from './dto/create-treatment-plan.dto';
import { UpdateTreatmentPlanDto } from './dto/update-treatment-plan.dto';
import { CustomerRepository } from '../customers/repository/customer.repository';
import { ServicesRepository } from '../services/repository/service.repository';
import { PrismaService } from 'src/database/prisma.service';

@Injectable()
export class TreatmentPlansService {
  constructor(private readonly customerRepository: CustomerRepository, private readonly servicesRepository: ServicesRepository, private readonly prisma: PrismaService) { }
  async createTreatmentPlan(createdto: CreateTreatmentPlanDto) {
    const existingCustomer = await this.customerRepository.findOne(createdto.customerId);
    if (!existingCustomer) {
      throw new Error('Customer not found');
    }

    const existingService = await this.servicesRepository.findOne(createdto.serviceId);
    if (!existingService) {
      throw new Error('Service not found');
    }
    const treatmentPlan = await this.prisma.treatmentPlan.create({
      data: createdto,
    });
    return treatmentPlan;
  }

  async findAll(filters: { customerId?: number, serviceId?: number }) {
    return this.prisma.treatmentPlan.findMany(
      {
        where: {
          customerId: filters.customerId,
          serviceId: filters.serviceId,
        },
        include: {
          customer: true,
          service: true,
        },
      });
  }

  async findOne(id: number) {
    const plan = await this.prisma.treatmentPlan.findUnique({
      where: { id },
      include: {
        treatmentLogs: true,
        customer: true,
        service: true,
      },
    });
    if (!plan) {
      throw new Error('Treatment Plan not found');
    }
    return plan;
  }

  async update(id: number, updatedto: UpdateTreatmentPlanDto) {
    const existingPlan = await this.prisma.treatmentPlan.findUnique({ where: { id } });
    if (!existingPlan) {
      throw new Error('Treatment Plan not found');
    }
    const updatedPlan = await this.prisma.treatmentPlan.update({
      where: { id },
      data: updatedto,
    });
    return updatedPlan;
  }
  async remove(id: number) {
    await this.findOne(id); // Ensure the plan exists
    await this.prisma.treatmentPlan.delete({ where: { id } });
    return { message: 'Treatment Plan deleted successfully' };
  }
}