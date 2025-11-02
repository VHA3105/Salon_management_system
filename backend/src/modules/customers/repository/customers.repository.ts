/* eslint-disable prettier/prettier */
import { PrismaService } from "src/database/prisma/prisma.service";
import { UpdateCustomerDto } from "../dto/update-customer.dto";
import { CreateCustomerDto } from "../dto/create-customer.dto";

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
        const id = Number(query);
        const isNumber = !Number.isNaN(id);

        const where: any = {
            OR: [
                // chỉ dùng contains trên trường string
                { nameCustomer: { contains: query, mode: 'insensitive' } },
                { phone: { contains: query, mode: 'insensitive' } },
                { address: { contains: query, mode: 'insensitive' } },
            ],
        };

        if (isNumber) {
            where.OR.unshift({ id }); // thêm so sánh id = number
        }

        return this.prisma.customer.findMany({ where });
    }
}