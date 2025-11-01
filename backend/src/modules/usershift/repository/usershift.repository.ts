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

    async findOne(id: number) {
        if (!id) {
            throw new NotFoundException();
        }
        return this.prisma.userShift.findUnique({ where: { id } });
    }

    async update(id: number, data: UpdateUsershiftDto) {
        if (!id) {
            throw new NotFoundException();
        }
        return this.prisma.userShift.update({ where: { id }, data });
    }

    async remove(id: number) {
        if (!id) {
            throw new NotFoundException();
        }
        return this.prisma.userShift.delete({ where: { id } });
    }
}