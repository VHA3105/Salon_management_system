/* eslint-disable prettier/prettier */
import { BadRequestException, Injectable } from '@nestjs/common';
import { CreateBillDto } from './dto/create-bill.dto';
import { UpdateBillDto } from './dto/update-bill.dto';
import { PrismaService } from 'src/database/prisma.service';
import { ItemType } from './dto/create-bill-detail.dto';

@Injectable()
export class BillsService {
  constructor(readonly prismaService: PrismaService) { }

  async create(createDto: CreateBillDto) {
    const calculatedTotal = createDto.details.reduce((sum, item) => {
      const discount = item.discountPercent || 0;
      const finalPrice = Number(item.price) * (1 - discount / 100);
      return sum + finalPrice;
    }, 0);

    return await this.prismaService.bill.create({
      data: {
        userId: createDto.userId,
        customerId: createDto.customerId,
        nameUser: createDto.nameUser,
        dateEst: new Date(),
        status: 'PAID',

        totalValue: calculatedTotal,
        totalPayment: createDto.totalPayment,

        details: {
          create: createDto.details.map((detail) => ({
            itemId: detail.itemId,
            typeItem: detail.typeItem,
            quantity: detail.price,
            price: detail.price,
            discountPercent: detail.discountPercent || 0,
          })),
        },
      },
      include: { details: true },
    });
  }

  findAll() {
    return this.prismaService.bill.findMany({
      include: { customer: true, user: true },
    });
  }

  async findOne(id: number) {
    const bill = await this.prismaService.bill.findUnique({
      where: { id },
      include: { details: true, customer: true, user: true },
    });
    if (!bill) {
      throw new BadRequestException('Bill not found');
    }
    return bill;
  }

  cancelBill(id: number) {
    return this.prismaService.bill.update({
      where: { id },
      data: { status: 'CANCELED' },
    });
  }


}
