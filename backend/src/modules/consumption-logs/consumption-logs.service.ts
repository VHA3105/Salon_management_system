/* eslint-disable prettier/prettier */
import { Injectable } from '@nestjs/common';
import { UpdateConsumptionLogDto } from './dto/update-consumption-log.dto';
import { PrismaService } from 'src/database/prisma.service';

@Injectable()
export class ConsumptionLogsService {
  constructor(private readonly prisma: PrismaService) { }

  async update(id: number, updateConsumptionLogDto: UpdateConsumptionLogDto) {

    const existingLog = await this.prisma.consumptionLog.findUnique({
      where: { id },
    });
    if (!existingLog) {
      throw new Error('Consumption log not found');
    }

    return this.prisma.consumptionLog.update({
      where: { id },
      data: updateConsumptionLogDto,
    });


  }

  async remove(id: number) {
    const existingLog = await this.prisma.consumptionLog.findUnique({
      where: { id },
    });
    if (!existingLog) {
      throw new Error('Consumption log not found');
    }
    return this.prisma.consumptionLog.delete({
      where: { id },
    });
  }

  async getConsumptionReport(productId: number, startDate: Date, endDate: Date) {
    const results = await this.prisma.consumptionLog.aggregate({
      _sum: {
        numberUsed: true,
      },
      where: {
        productId,
        treatmentLog: {
          appointment: {
            startTime: {
              gte: startDate,
              lte: endDate
            }
          }
        }
      },
    })
    return results._sum.numberUsed || 0;
  }
}
