import { Injectable } from '@nestjs/common';
import { CreateServiceResourceDto } from './dto/create-service-resource.dto';
import { UpdateServiceResourceDto } from './dto/update-service-resource.dto';

@Injectable()
export class ServiceResourcesService {
  create(createServiceResourceDto: CreateServiceResourceDto) {
    return 'This action adds a new serviceResource';
  }

  findAll() {
    return `This action returns all serviceResources`;
  }

  findOne(id: number) {
    return `This action returns a #${id} serviceResource`;
  }

  update(id: number, updateServiceResourceDto: UpdateServiceResourceDto) {
    return `This action updates a #${id} serviceResource`;
  }

  remove(id: number) {
    return `This action removes a #${id} serviceResource`;
  }
}
