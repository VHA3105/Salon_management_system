/* eslint-disable prettier/prettier */
import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../../database/prisma/prisma.service';
import { RegisterDto } from '../dto/register.dto';
@Injectable()
export class AuthRepository {
    constructor(private prisma: PrismaService) { }

    async findByEmail(email: string) {
        return this.prisma.user.findUnique({
            where: { email },
            select: { id: true, email: true, password: true, name: true, role: { select: { name: true } } }
        });
    }

    async register(data: RegisterDto) {
        return this.prisma.user.create({
            data: {
                email: data.email,
                password: data.password,
                name: data.name,
                role: { connect: { id: data.roleId } }
            },
            select: { id: true, email: true, name: true, role: { select: { name: true } } }
        });
    }

    async findById(id: number) {
        return this.prisma.user.findUnique({
            where: { id },
            include: { role: true }
        });
    }
}