/* eslint-disable prettier/prettier */
import { CreateUsershiftDto } from "../dto/create-usershift.dto";
import { UpdateUsershiftDto } from "../dto/update-usershift.dto";
import { PrismaService } from "src/database/prisma/prisma.service";
import { NotFoundException } from "@nestjs/common";

export class UserShiftRepository {
    constructor(private readonly prisma: PrismaService) { }

    async create(data: CreateUsershiftDto) {
        return await this.prisma.userShift.create({ data });
    }

    async findUserByDate(userId: number, date: Date) {
        const userShift = await this.prisma.userShift.findFirst({
            where: {
                userId,
                dayApply: date,
            },
        });
        return userShift;
    }

    async findAll() {
        return this.prisma.userShift.findMany();
    }

    // find by composite key: (userId, shiftId, dayApply)
    async findUserId(userId: number) {
        if (!userId) {
            throw new NotFoundException();
        }
        return this.prisma.userShift.findMany({ where: { userId } });
    }

    async findShiftId(shiftId: number) {
        if (!shiftId) {
            throw new NotFoundException();
        }
        return this.prisma.userShift.findMany({ where: { shiftId } });
    }

    // update by composite key
    async updateUserId(userId: number, data: UpdateUsershiftDto) {
        if (!userId) {
            throw new NotFoundException();
        }
        return this.prisma.userShift.updateMany({
            where: { userId },
            data: data as any,
        });
    }

    async updateShiftId(shiftId: number, data: UpdateUsershiftDto) {
        if (!shiftId) {
            throw new NotFoundException();
        }
        return this.prisma.userShift.updateMany({
            where: { shiftId },
            data: data as any,
        });
    }
    // delete by composite key
    async removeUserId(userId: number) {
        if (!userId) {
            throw new NotFoundException();
        }
        return this.prisma.userShift.deleteMany({
            where: { userId },
        });
    }

    async removeByShiftId(shiftId: number) {
        if (!shiftId) {
            throw new NotFoundException();
        }
        return this.prisma.userShift.deleteMany({
            where: { shiftId },
        });
    }
}