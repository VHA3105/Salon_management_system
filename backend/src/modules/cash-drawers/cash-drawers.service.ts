/* eslint-disable prettier/prettier */
import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { OpenShiftDto } from './dto/open-cash-drawer.dto';
import { CloseShiftDto } from './dto/close-cash-drawer.dto';
import { PrismaService } from 'src/database/prisma.service';
import { PaymentMethod } from '../payments/dto/create-payment.dto';

@Injectable()
export class CashDrawersService {
  constructor(private readonly prisma: PrismaService) { }

  async openShift(userId: number, openShiftDto: OpenShiftDto) {

    const today = new Date();
    today.setHours(0, 0, 0, 0);

    const existingShift = await this.prisma.cashDrawer.findFirst({
      where: {
        userId,
        dateReceipt: today,
      },
    });
    if (existingShift) {
      throw new BadRequestException('Ca làm việc đã được mở cho ngày hôm nay.');
    }

    return this.prisma.cashDrawer.create({
      data: {
        userId,
        firstShift: openShiftDto.firstShift,
        dateReceipt: today,
        lastReal: 0,
      },

    });
  }

  async closeShift(userId: number, closeShiftDto: CloseShiftDto) {
    const today = new Date();
    today.setHours(0, 0, 0, 0);

    const drawer = await this.prisma.cashDrawer.findFirst({
      where: {
        userId,
        dateReceipt: today,
      },
    });

    if (!drawer) {
      throw new NotFoundException('Không tìm thấy ca làm việc để đóng cho ngày hôm nay.');
    }

    const payment = await this.prisma.payment.findMany({
      where: {
        method: PaymentMethod.CASH,
        bill: {
          userId,
          dateEst: {
            gte: today,
          }
        }
      }
    });

    const totalSystemCash = payment.reduce((sum, p) => {
      const amount = Number(p.total);
      return p.isRefund ? sum - amount : sum + amount;
    }, 0);

    const startMoney = Number(drawer.firstShift)
    const realMoney = closeShiftDto.lastReal;
    const expectedMoney = startMoney + totalSystemCash
    const difference = realMoney - expectedMoney

    const updatedDrawer = await this.prisma.cashDrawer.update({
      where: { id: drawer.id },
      data: {
        lastReal: closeShiftDto.lastReal,
      },
    });

    return {
      drawer: updatedDrawer,
      report: {
        startMoney,
        totalSystemCash,
        expectedMoney,
        realMoney,
        difference,
        status: difference === 0 ? 'balanced' : difference > 0 ? 'excess' : 'shortage',
      }
    }
  }

  async getCurrentShift(userId: number) {
    const today = new Date();
    today.setHours(0, 0, 0, 0);

    return this.prisma.cashDrawer.findFirst({
      where: { userId, dateReceipt: today },
    });
  }
}
