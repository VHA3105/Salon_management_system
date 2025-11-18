/* eslint-disable prettier/prettier */
import { Controller, Get, Post, Body, Param, Delete, ParseIntPipe } from '@nestjs/common';
import { ServiceResourcesService } from './service-resources.service';
import { CreateServiceResourceDto } from './dto/create-service-resource.dto';


@Controller('service-resources')
export class ServiceResourcesController {
  constructor(private readonly serviceResourcesService: ServiceResourcesService) { }

  @Post()
  create(@Body() createServiceResourceDto: CreateServiceResourceDto) {
    return this.serviceResourcesService.create(createServiceResourceDto);
  }

  @Get('service/:id')
  findAllByService(@Param('id', ParseIntPipe) serviceId: number) {
    return this.serviceResourcesService.findAllService(serviceId);
  }

  @Get('/resource/:id')
  findAllResources(@Param('id', ParseIntPipe) resourceId: number) {
    return this.serviceResourcesService.findAllResources(resourceId);
  }



  @Delete(':serviceId/:resourceId')
  remove(
    @Param('serviceId', ParseIntPipe) serviceId: number,
    @Param('resourceId', ParseIntPipe) resourceId: number,
  ) {
    return this.serviceResourcesService.remove(serviceId, resourceId);
  }
}
