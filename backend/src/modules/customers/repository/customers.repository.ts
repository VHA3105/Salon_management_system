/* eslint-disable prettier/prettier */
import { PrismaService } from "src/database/prisma/prisma.service";
import { UpdateCustomerDto } from "../update-customer.dto";
import { CreateCustomerDto } from "../create-customer.dto";

export class CustomersRepository {
    constructor(private readonly prisma: PrismaService) { }

    async create(data: CreateCustomerDto) {
        return this.prisma.customer.create({ data });
    }

    async findAll() {
        return this.prisma.customer.findMany();
    }

    async findOne(id: number) {
        return this.prisma.customer.findUnique({ where: { id } });
    }

    async update(id: number, data: UpdateCustomerDto) {
        return this.prisma.customer.update({ where: { id }, data });
    }

    async remove(id: number) {
        return this.prisma.customer.delete({ where: { id } });
    }

    async searchCustomers(query: string) {
        return this.prisma.customer.findMany({
            where: {
                OR: [
                    { id: { contains: query, mode: 'insensitive' } },
                    { name: { contains: query, mode: 'insensitive' } },
                ],
            },
        });
    }
}