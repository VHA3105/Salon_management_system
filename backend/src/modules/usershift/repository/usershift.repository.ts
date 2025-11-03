/* eslint-disable prettier/prettier */
import { CreateUsershiftDto } from "../dto/create-usershift.dto";
import { UpdateUsershiftDto } from "../dto/update-usershift.dto";
import { PrismaService } from "src/database/prisma.service";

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
        return this.prisma.userShift.findMany({ where: { userId } });
    }

    async findShiftId(shiftId: number) {
        return this.prisma.userShift.findMany({ where: { shiftId } });
    }

    // update by composite key
    async updateUserId(userId: number, data: UpdateUsershiftDto) {
        return this.prisma.userShift.updateMany({
            where: { userId },
            data,
        });
    }

    async updateShiftId(shiftId: number, data: UpdateUsershiftDto) {
        return this.prisma.userShift.updateMany({
            where: { shiftId },
            data,
        });
    }
    // delete by composite key
    async removeUserId(userId: number) {
        return this.prisma.userShift.deleteMany({
            where: { userId },
        });
    }

    async removeByShiftId(shiftId: number) {
        return this.prisma.userShift.deleteMany({
            where: { shiftId },
        });
    }
}