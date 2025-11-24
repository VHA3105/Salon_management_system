/* eslint-disable prettier/prettier */
import { Injectable } from '@nestjs/common';
import { CreatePayrollTotalDto } from './dto/create-payroll-total.dto';
import { UpdatePayrollTotalDto } from './dto/update-payroll-total.dto';
import { PrismaService } from 'src/database/prisma.service';

@Injectable()
export class PayrollTotalsService {
  constructor(readonly prisma: PrismaService) { }

  async savePayrollTotal(data: CreatePayrollTotalDto) {
    const payrollDays = new Date(data.timePayroll);
    payrollDays.setHours(0, 0, 0, 0);
    payrollDays.setDate(1);

    return this.prisma.payrollTotal.upsert({
      where: {
        userId_timePayroll: {
          userId: data.userId,
          timePayroll: payrollDays,
        }
      },
      update: {
        salaryBasic: data.salaryBasic,
        sumBonus: data.sumBonus,
      },
      create: {
        userId: data.userId,
        timePayroll: payrollDays,
        salaryBasic: data.salaryBasic,
        sumBonus: data.sumBonus,
      }
    });
  }

  async getMonthlyReport(mouth: string) {
    const payrollDate = new Date(mouth);
    payrollDate.setHours(0, 0, 0, 0);
    payrollDate.setDate(1);

    const list = await this.prisma.payrollTotal.findMany({
      where: {
        timePayroll: payrollDate,
      },
      include: {
        user: true,
      },
      orderBy: {
        user: { name: 'asc' },
      },
    });

    return list.map((item) => {
      const basic = Number(item.salaryBasic);
      const bonus = Number(item.sumBonus);
      return {
        payrollId: item.id,
        userId: item.userId,
        userName: item.user.name,
        salaryBasic: basic,
        sumBonus: bonus,
        totalSalary: basic + bonus,
      }
    })
  }

  async caculateSumBonus(userId: number, timePayroll: string) {
    const date = new Date(timePayroll);
    const startDate = new Date(date.getFullYear(), date.getMonth(), 1);
    const endDate = new Date(date.getFullYear(), date.getMonth() + 1, 0);

    const appointments = await this.prisma.appointment.findMany({
      where: {
        ktvId: userId,
        status: "Done",
        startTime: {
          gte: startDate,
          lte: endDate,
        }
      },
      include: {
        service: true
      }
    });

    const COMMISSION_RATE = 0.1; // 10% commission rate
    const bonus = appointments.reduce((sum, appointments) => {
      return sum + (Number(appointments.service.price) * COMMISSION_RATE);
    }, 0);

    return { userId, bonus };

  }
}
