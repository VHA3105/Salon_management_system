/* eslint-disable prettier/prettier */

import { Injectable } from "@nestjs/common";
import { PrismaService } from '../../../database/prisma.service';
import { UpdateCustomerDto } from "../dto/update-customer.dto";
import { CreateCustomerDto } from "../dto/create-customer.dto";

@Injectable()
export class CustomerRepository {
    constructor(private prisma: PrismaService) { }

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

    async searchCustomers(filter: any) {
        return this.prisma.customer.findMany({ where: filter });
    }

}