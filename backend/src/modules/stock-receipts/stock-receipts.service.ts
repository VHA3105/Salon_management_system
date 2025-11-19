/* eslint-disable prettier/prettier */
import { Injectable } from '@nestjs/common';
import { CreateStockReceiptDto } from './dto/create-stock-receipt.dto';
import { UpdateStockReceiptDto } from './dto/update-stock-receipt.dto';
import { PrismaService } from 'src/database/prisma.service';
@Injectable()
export class StockReceiptsService {
  constructor(private prisma: PrismaService) { }

  createReceipt(data: CreateStockReceiptDto) {
    return this.prisma.stockReceipt.create({
      data: {
        productId: data.productId,
        importQuantity: data.importQuantity,
        dateEntry: data.dateEntry,
        priceOriginal: data.priceOriginal,
        exDate: data.exDate,
      },
    });
  }

  findAllReceipts() {
    return this.prisma.stockReceipt.findMany({ include: { product: true } });
  }

  findReceiptByProductId(productId: number) {
    return this.prisma.stockReceipt.findUnique({
      where: { id: productId },
      include: { product: true },
    });
  }

  deleteReceipt(id: number) {
    return this.prisma.stockReceipt.delete({
      where: { id },
    });
  }

  updateReceipt(id: number, data: UpdateStockReceiptDto) {
    return this.prisma.stockReceipt.update({
      where: { id },
      data: {
        productId: data.productId,
        importQuantity: data.importQuantity,
        dateEntry: data.dateEntry,
        priceOriginal: data.priceOriginal,
        exDate: data.exDate,
      },
    });
  }

  filterReceiptsByDateRange(startDate: Date, endDate: Date) {
    return this.prisma.stockReceipt.findMany({
      where: {
        dateEntry: {
          gte: startDate,
          lte: endDate,
        },
      },
      include: { product: true },
    });
  }

  async AlartExpiredProducts(daysThreshold: number = 30) {
    const today = new Date();
    const futureDate = new Date(today);
    futureDate.setDate(today.getDate() + daysThreshold);
    const result = await this.prisma.stockReceipt.findMany({
      where: {
        exDate: {
          gte: today,
          lte: futureDate,
        },
      },
      include: { product: true },
      orderBy: { exDate: 'asc' },
    });
    return result.map((item) => {
      let daysLeft: number | null = null;

      if (item.exDate) {
        const exDateMidnight = new Date(item.exDate);
        exDateMidnight.setHours(0, 0, 0, 0);
        const timeLeft = exDateMidnight.getTime() - today.getTime();
        daysLeft = Math.ceil(timeLeft / (1000 * 3600 * 24));
      }
      return {
        ...item,
        daysRemaining: daysLeft,
      };
    });
  }

  async getFinancialReport(startDate: Date, endDate: Date) {
    const receipts = await this.prisma.stockReceipt.findMany({
      where: {
        dateEntry: {
          gte: startDate,
          lte: endDate,
        },
      },
      select: {
        importQuantity: true,
        priceOriginal: true,
      },
    });

    const totalCost = receipts.reduce((total, item) => {
      return total + (item.importQuantity * Number(item.priceOriginal));
    }, 0);
    return { totalCost };
  }

}
