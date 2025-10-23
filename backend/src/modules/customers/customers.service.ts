/* eslint-disable prettier/prettier */
import { Injectable } from '@nestjs/common';
import { CreateCustomerDto } from './dto/create-customer.dto';
import { UpdateCustomerDto } from './dto/update-customer.dto';
import { CustomersRepository } from './dto/repository/customers.repository';

@Injectable()
export class CustomersService {
  constructor(private readonly customersRepository: CustomersRepository) { }


  create(data: CreateCustomerDto) {
    return this.customersRepository.create(data);
  }

  findAll() {
    return this.customersRepository.findAll();
  }

  findOne(id: number) {
    return this.customersRepository.findOne(id);
  }

  update(id: number, updateCustomerDto: UpdateCustomerDto) {
    return this.customersRepository.update(id, updateCustomerDto);
  }

  remove(id: number) {
    return this.customersRepository.remove(id);
  }

  searchCustomers(query: string) {
    return this.customersRepository.searchCustomers(query);
  }
}
