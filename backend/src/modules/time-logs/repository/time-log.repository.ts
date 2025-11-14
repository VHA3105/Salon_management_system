/* eslint-disable prettier/prettier */
import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../../database/prisma.service';
@Injectable()
export class TimeLogRepository {
    constructor(readonly prisma: PrismaService) { }

    findToDayByuserAndShift(userId: number, shiftId: number) {
        const startOfDay = new Date();
        startOfDay.setHours(0, 0, 0, 0);
        const endOfDay = new Date();
        endOfDay.setHours(23, 59, 59, 999);
        return this.prisma.timeLog.findFirst({
            where: {
                userId,
                checkInTimeShift: {
                    gte: startOfDay,
                    lt: endOfDay,
                },
                shiftId,
            },
        });
    }

    createLog(userId: number, shiftId: number) {
        return this.prisma.timeLog.create({
            data: {
                userId,
                shiftId,
                checkInTimeShift: new Date(),
            },
        });
    }

    updateCheckout(logId: number, shiftId: number) {
        return this.prisma.timeLog.update({
            where: {
                id: logId,
                checkOutTimeShift: null,
                shiftId,
            },
            data: {
                checkOutTimeShift: new Date(),
            },
        });
    }

    findById(logId: number) {
        return this.prisma.timeLog.findUnique({
            where: {
                id: logId,
            },
        });
    }

    findAll(filters?: Record<string, any>) {
        return this.prisma.timeLog.findMany({ where: filters || {} });
    }

    findLogByUser(userId: number, fromDate: Date, toDate: Date) {
        return this.prisma.timeLog.findMany({
            where: {
                userId,
                checkInTimeShift: {
                    gte: fromDate,
                    lte: toDate,
                },
            },
            orderBy: { checkInTimeShift: 'asc' },
        });
    }

    updateLog(logId: number, data: any) {
        return this.prisma.timeLog.update({
            where: {
                id: logId,
            },
            data,
        });
    }

    deleteLog(logId: number) {
        return this.prisma.timeLog.delete({
            where: {
                id: logId,
            },
        });
    }
}