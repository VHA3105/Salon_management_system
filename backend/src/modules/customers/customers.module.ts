/* eslint-disable prettier/prettier */
import { Module } from '@nestjs/common';
import { CustomersService } from './customers.service';
import { CustomersController } from './customers.controller';
import { PrismaModule } from '../../database/prisma.module'; // nếu repository dùng PrismaService
import { CustomerRepository } from './repository/customer.repository';

@Module({
  imports: [PrismaModule], // nếu cần
  controllers: [CustomersController],
  providers: [CustomersService, CustomerRepository],
})
export class CustomersModule { }
