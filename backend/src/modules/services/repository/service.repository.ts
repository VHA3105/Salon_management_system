/* eslint-disable prettier/prettier */
import { PrismaService } from "src/database/prisma/prisma.service";
import { CreateServiceDto } from "../dto/create-service.dto";
import { UpdateServiceDto } from "../dto/update-service.dto";

export class ServiceRepository {
    constructor(private readonly prisma: PrismaService) { }

    async create(data: CreateServiceDto) {
        return this.prisma.service.create({ data });
    }

    async findAll() {
        return this.prisma.service.findMany();
    }

    async findOne(id: number) {
        return this.prisma.service.findUnique({ where: { id } });
    }

    async update(id: number, data: UpdateServiceDto) {
        return this.prisma.service.update({ where: { id }, data });
    }

    async remove(id: number) {
        return this.prisma.service.delete({ where: { id } });
    }

    async searchServices(query: string) {
        return this.prisma.service.findMany({
            where: {
                OR: [
                    { id: { contains: query, mode: 'insensitive' } },
                    { name: { contains: query, mode: 'insensitive' } },
                ],
            },
        });
    }

}