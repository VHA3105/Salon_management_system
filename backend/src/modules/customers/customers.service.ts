/* eslint-disable prettier/prettier */
import { Injectable } from '@nestjs/common';
import { CreateCustomerDto } from './dto/create-customer.dto';
import { UpdateCustomerDto } from './dto/update-customer.dto';
import { CustomerRepository } from './repository/customer.repository';

@Injectable()
export class CustomersService {
  constructor(private readonly customerRepository: CustomerRepository) { }

  create(data: CreateCustomerDto) {
    return this.customerRepository.create(data);
  }

  findAll() {
    return this.customerRepository.findAll();
  }

  findOne(id: number) {
    return this.customerRepository.findOne(id);
  }

  update(id: number, data: UpdateCustomerDto) {
    return this.customerRepository.update(id, data);
  }

  remove(id: number) {
    return this.customerRepository.remove(id);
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
    return await this.customerRepository.searchCustomers(where);
  }
}
