/* eslint-disable prettier/prettier */
import { Injectable, UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt/dist/jwt.service';
import { PrismaService } from '../../database/prisma/prisma.service';
import { LoginDto } from './dto/login.dto';
import { RegisterDto } from './dto/register.dto';
import * as bcrypt from 'bcrypt';
import { AuthRepository } from './repository/auth.respository';


@Injectable()
export class AuthService {
    // Auth service methods will be implemented here
    constructor(
        private prisma: PrismaService,
        private jwtService: JwtService,
        private AuthRepository: AuthRepository
    ) { }

    async register(data: RegisterDto) {

        const existing = await this.AuthRepository.findByEmail(data.email);
        if (existing) {
            throw new UnauthorizedException('Email already registered');
        }


        const hashedPassword = await bcrypt.hash(data.password, 10);

        const user = await this.AuthRepository.register({
            ...data,
            password: hashedPassword
        });

        return {
            message: 'Registration successful',
            user: {
                id: user.id,
                email: user.email,
                name: user.name,
                role: user.role.name
            }
        };
    }

    async login(data: LoginDto) {
        const user = await this.AuthRepository.findByEmail(data.email);

        if (!user) throw new UnauthorizedException('Email is not registered');

        const isPasswordValid = await bcrypt.compare(data.password, user.password);
        if (!isPasswordValid) throw new UnauthorizedException('Password is incorrect');

        const payload = { sub: user.id, email: user.email, role: user.role.name };
        return {
            message: 'Login successful',
            token: this.jwtService.sign(payload)
        };
    }

    async validateUser(userId: number) {
        return this.AuthRepository.findById(userId);
    }
}
