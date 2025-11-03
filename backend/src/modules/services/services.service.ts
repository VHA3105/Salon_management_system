/* eslint-disable prettier/prettier */
import { Injectable } from '@nestjs/common';
import { CreateServiceDto } from './dto/create-service.dto';
import { UpdateServiceDto } from './dto/update-service.dto';

import { ServicesRepository } from './repository/service.repository';

@Injectable()
export class ServicesService {
  constructor(private readonly servicesRepository: ServicesRepository) { }

  async create(data: CreateServiceDto) {
    return this.servicesRepository.create(data);
  }

  async findAll() {
    return this.servicesRepository.findAll();
  }

  async findOne(id: number) {
    return this.servicesRepository.findOne(id);
  }

  async update(id: number, data: UpdateServiceDto) {
    return this.servicesRepository.update(id, data);
  }

  async remove(id: number) {
    return this.servicesRepository.remove(id);
  }

  async searchServices(query: string) {
    const id = Number(query);
    const isNumber = !Number.isNaN(id);

    const filters: any[] = [{ name: { contains: query, mode: 'insensitive' } }];
    if (isNumber) filters.unshift({ id });

    // gọi xuống repository
    return this.servicesRepository.searchServices(filters);
  }
}
