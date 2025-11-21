/* eslint-disable prettier/prettier */
import { Injectable, NotFoundException } from '@nestjs/common';
import { CreatePaymentDto } from './dto/create-payment.dto';
import { PrismaService } from 'src/database/prisma.service';

@Injectable()
export class PaymentsService {
  constructor(readonly prismaService: PrismaService) { }

  async create(createPaymentDto: CreatePaymentDto) {
    return this.prismaService.$transaction(async (t) => {
      const bill = await t.bill.findUnique({
        where: { id: createPaymentDto.billId },
      });

      if (!bill) {
        throw new NotFoundException('Bill not found');
      }

      const payment = await t.payment.create({
        data: {
          billId: createPaymentDto.billId,
          total: createPaymentDto.total,
          method: createPaymentDto.method,
          isRefund: createPaymentDto.isRefund || false,
        },
      });

      const updateBill = createPaymentDto.isRefund ? { decrement: createPaymentDto.total } : { increment: createPaymentDto.total };

      const updatedBill = await t.bill.update({
        where: { id: createPaymentDto.billId },
        data: {
          totalPayment: updateBill,
        },
      })

      if (Number(updatedBill.totalPayment) >= Number(updatedBill.totalValue)) {
        await t.bill.update({
          where: { id: createPaymentDto.billId },
          data: { status: 'Paid' }
        });
      }

      return payment;
    })

  }

  async findAll() {
    return this.prismaService.payment.findMany({
      include: { bill: true },
    });
  }

  async findAllByBill(billId: number) {
    return this.prismaService.payment.findMany({
      where: { billId },
      orderBy: { id: 'desc' },
    });
  }
}
