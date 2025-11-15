/* eslint-disable prettier/prettier */
import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { CreateTreatmentLogDto } from './dto/create-treatment-log.dto';
import { UpdateTreatmentLogDto } from './dto/update-treatment-log.dto';
import { PrismaService } from 'src/database/prisma.service';

@Injectable()
export class TreatmentLogsService {
  constructor(private prisma: PrismaService) { }
  async createTreatmentLog(createDto: CreateTreatmentLogDto) {
    return this.prisma.$transaction(async (tx) => {
      const { consumptions, ...logData } = createDto;

      const treatmentPlan = await tx.treatmentPlan.findUnique({
        where: { id: logData.treatmentPlanId },
      });

      if (!treatmentPlan) {
        throw new NotFoundException(
          `Không tìm thấy TreatmentPlan với ID ${logData.treatmentPlanId}`,
        );
      }

      if (treatmentPlan.usedTime >= treatmentPlan.sumTime) {
        throw new BadRequestException('Gói điều trị này đã được sử dụng hết.');
      }

      if (treatmentPlan.exDate && new Date() > treatmentPlan.exDate) {
        throw new BadRequestException('Gói điều trị này đã hết hạn.');
      }

      const updateTreatmentPlan = await tx.treatmentPlan.update({
        where: { id: logData.treatmentPlanId },
        data: {
          usedTime: { increment: 1 },
        },
      });

      const newLog = await tx.treatmentLog.create({
        data: {
          ...logData,
          consumptionLogs: {
            create: consumptions?.map(cons => ({
              productId: cons.productId,
              numberUsed: cons.numberUsed,
            })),
          },
        },
        include: { consumptionLogs: true },
      });
      return { newLog, updateTreatmentPlan };
    });
  }

  async findAllTreatmentLog(filters: { treatmentPlanId?: number, appointmentId?: number }) {
    return this.prisma.treatmentLog.findMany({
      where: {
        treatmentPlanId: filters.treatmentPlanId,
        appointmentId: filters.appointmentId,
      },
      include: { consumptionLogs: true },
    });
  }

  async findOneTreatmentLog(id: number) {
    const log = await this.prisma.treatmentLog.findUnique({
      where: { id },
      include: { consumptionLogs: true },
    });

    if (!log) {
      throw new NotFoundException(`Không tìm thấy TreatmentLog với ID ${id}`);
    }
    return log;
  }

  async updateTreatmentLog(id: number, updateDto: UpdateTreatmentLogDto) {
    const existingLog = await this.prisma.treatmentLog.findUnique({ where: { id } });
    if (!existingLog) {
      throw new NotFoundException(`Không tìm thấy TreatmentLog với ID ${id}`);
    }
    const updatedLog = await this.prisma.treatmentLog.update({
      where: { id },
      data: updateDto,
      include: { consumptionLogs: true },
    });
    return updatedLog;
  }

  async removeTreatmentLog(id: number) {
    return this.prisma.$transaction(async (tx) => {
      const existingLog = await this.prisma.treatmentLog.findUnique({ where: { id } });
      if (!existingLog) {
        throw new NotFoundException(`Không tìm thấy TreatmentLog với ID ${id}`);
      }
      await tx.consumptionLog.deleteMany({
        where: { logDetailId: id },
      });
      await tx.treatmentLog.delete({ where: { id } });
      if (existingLog.treatmentPlanId) {
        await tx.treatmentPlan.update({
          where: { id: existingLog.treatmentPlanId },
          data: {
            usedTime: { decrement: 1 },
          },
        });
        return { message: 'Xóa TreatmentLog thành công' };
      }
    });
  }
}


