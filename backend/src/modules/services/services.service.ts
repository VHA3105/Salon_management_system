/* eslint-disable prettier/prettier */
import { Injectable } from '@nestjs/common';
import { CreateServiceDto } from './dto/create-service.dto';
import { UpdateServiceDto } from './dto/update-service.dto';
import { ServiceRepository } from './repository/service.repository';
@Injectable()
export class ServicesService {
  constructor(private readonly serviceRepository: ServiceRepository) { }

  create(createServiceDto: CreateServiceDto) {
    return this.serviceRepository.create(createServiceDto);
  }

  findAll() {
    return this.serviceRepository.findAll();
  }

  findOne(id: number) {
    return this.serviceRepository.findOne(id);
  }

  update(id: number, updateServiceDto: UpdateServiceDto) {
    return this.serviceRepository.update(id, updateServiceDto);
  }

  remove(id: number) {
    return this.serviceRepository.remove(id);
  }

  searchServices(query: string) {
    return this.serviceRepository.searchServices(query);
  }
}
