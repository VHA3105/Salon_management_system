/* eslint-disable prettier/prettier */
import { CreateShiftDto } from "../dto/create-shift.dto";
import { UpdateShiftDto } from "../dto/update-shift.dto";
import { PrismaService } from "../../../database/prisma.service";
import { Injectable, NotFoundException } from "@nestjs/common";

@Injectable()
export class ShiftRepository {
    constructor(private readonly prisma: PrismaService) { }

    async create(data: CreateShiftDto) {
        return this.prisma.shift.create({ data });
    }

    async findAll() {
        return this.prisma.shift.findMany();
    }

    async findOne(id: number) {
        if (!id) {
            throw new NotFoundException();
        }
        return this.prisma.shift.findUnique({ where: { id } });
    }

    async update(id: number, data: UpdateShiftDto) {
        if (!id) {
            throw new NotFoundException();
        }
        return this.prisma.shift.update({ where: { id }, data });
    }

    async remove(id: number) {
        if (!id) {
            throw new NotFoundException();
        }
        return this.prisma.shift.delete({ where: { id } });
    }
}