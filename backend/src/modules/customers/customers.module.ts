/* eslint-disable prettier/prettier */
import { Module } from '@nestjs/common';
import { CustomersService } from './customers.service';
import { CustomersController } from './customers.controller';
import { CustomersRepository } from './repository/customers.repository';
import { PrismaModule } from '../../database/prisma/prisma.module'; // nếu repository dùng PrismaService

@Module({
  imports: [PrismaModule], // nếu cần
  controllers: [CustomersController],
  providers: [CustomersService, CustomersRepository],
})
export class CustomersModule { }
