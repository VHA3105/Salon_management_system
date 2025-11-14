/* eslint-disable prettier/prettier */
import { Controller, Get, Post, Body, Patch, Param, Delete, ParseIntPipe, Query } from '@nestjs/common';
import { TreatmentPlansService } from './treatment-plans.service';
import { CreateTreatmentPlanDto } from './dto/create-treatment-plan.dto';
import { UpdateTreatmentPlanDto } from './dto/update-treatment-plan.dto';

@Controller('treatment-plans')
export class TreatmentPlansController {
  constructor(private readonly treatmentPlansService: TreatmentPlansService) { }

  @Post()
  create(@Body() createdto: CreateTreatmentPlanDto) {
    return this.treatmentPlansService.createTreatmentPlan(createdto);
  }

  @Get()
  findAll(
    @Query('customerId', new ParseIntPipe({ optional: true })) customerId?: number,
    @Query('serviceId', new ParseIntPipe({ optional: true })) serviceId?: number,
  ) {
    return this.treatmentPlansService.findAll({ customerId, serviceId });
  }

  @Get(':id')
  findOne(@Param('id', ParseIntPipe) id: number) {
    return this.treatmentPlansService.findOne(id);
  }

  @Patch(':id')
  update(@Param('id', ParseIntPipe) id: number, @Body() updateTreatmentPlanDto: UpdateTreatmentPlanDto) {
    return this.treatmentPlansService.update(id, updateTreatmentPlanDto);
  }

  @Delete(':id')
  remove(@Param('id', ParseIntPipe) id: number) {
    return this.treatmentPlansService.remove(id);
  }
}
