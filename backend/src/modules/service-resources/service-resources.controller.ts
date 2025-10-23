import { Controller, Get, Post, Body, Patch, Param, Delete } from '@nestjs/common';
import { ServiceResourcesService } from './service-resources.service';
import { CreateServiceResourceDto } from './dto/create-service-resource.dto';
import { UpdateServiceResourceDto } from './dto/update-service-resource.dto';

@Controller('service-resources')
export class ServiceResourcesController {
  constructor(private readonly serviceResourcesService: ServiceResourcesService) {}

  @Post()
  create(@Body() createServiceResourceDto: CreateServiceResourceDto) {
    return this.serviceResourcesService.create(createServiceResourceDto);
  }

  @Get()
  findAll() {
    return this.serviceResourcesService.findAll();
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.serviceResourcesService.findOne(+id);
  }

  @Patch(':id')
  update(@Param('id') id: string, @Body() updateServiceResourceDto: UpdateServiceResourceDto) {
    return this.serviceResourcesService.update(+id, updateServiceResourceDto);
  }

  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.serviceResourcesService.remove(+id);
  }
}
