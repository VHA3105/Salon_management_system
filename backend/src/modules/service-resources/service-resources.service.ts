/* eslint-disable prettier/prettier */
import { Injectable } from '@nestjs/common';
import { CreateServiceResourceDto } from './dto/create-service-resource.dto';
import { PrismaService } from 'src/database/prisma.service';


@Injectable()
export class ServiceResourcesService {
  constructor(readonly prisma: PrismaService) { }

  async create(data: CreateServiceResourceDto) {
    return await this.prisma.serviceResource.create({
      data: {
        serviceId: data.serviceId,
        resourceId: data.resourceId,
      }
    });
  }

  async findAllService(serviceId: number) {
    return await this.prisma.serviceResource.findMany({
      where: { serviceId },
      include: { resource: true },
    });
  }

  async findAllResources(resourceId: number) {
    return await this.prisma.serviceResource.findMany({
      where: { resourceId },
      include: { service: true },
    });
  }

  async remove(serviceId: number, resourceId: number) {
    return await this.prisma.serviceResource.delete({
      where: { serviceId_resourceId: { serviceId, resourceId } },
    });
  }


}
