/* eslint-disable prettier/prettier */
import { PrismaService } from "src/database/prisma/prisma.service";
import { CreateProductDto } from "../dto/create-product.dto";
import { UpdateProductDto } from "../dto/update-product.dto";
import { Prisma } from '@prisma/client';

export class ProductsRepository {
    constructor(private readonly prisma: PrismaService) { }

    async create(data: CreateProductDto) {
        const payload: Prisma.ProductCreateInput = {
            name: data.nameProduct, // hoặc tên trường phù hợp với schema
            calculation: data.calculation,
            minThreshold: data.minThreshold ?? 0,
            // map các field optional tương ứng...
        };

        return this.prisma.product.create({ data: payload });
    }

    async findAll() {
        return this.prisma.product.findMany();
    }

    async findOne(id: number) {
        return this.prisma.product.findUnique({ where: { id } });
    }

    async update(id: number, data: UpdateProductDto) {
        return this.prisma.product.update({ where: { id }, data });
    }

    async remove(id: number) {
        return this.prisma.product.delete({ where: { id } });
    }

    async searchProducts(query: string) {
        const id = Number(query);
        const isNumber = !Number.isNaN(id);

        const or: any[] = [
            { name: { contains: query, mode: 'insensitive' } },
        ];

        if (isNumber) {
            // id là Int, không hỗ trợ `contains` — dùng so sánh bằng
            or.unshift({ id });
        }

        return this.prisma.product.findMany({
            where: { OR: or },
        });
    }
}