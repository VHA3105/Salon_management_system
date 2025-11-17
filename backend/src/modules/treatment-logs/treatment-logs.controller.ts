/* eslint-disable prettier/prettier */
import { Controller, Get, Post, Body, Patch, Param, Delete, ParseIntPipe, Query } from '@nestjs/common';
import { TreatmentLogsService } from './treatment-logs.service';
import { CreateTreatmentLogDto } from './dto/create-treatment-log.dto';
import { UpdateTreatmentLogDto } from './dto/update-treatment-log.dto';

@Controller('treatment-logs')
export class TreatmentLogsController {
  constructor(private readonly treatmentLogsService: TreatmentLogsService) { }

  @Post()
  create(@Body() createTreatmentLogDto: CreateTreatmentLogDto) {
    return this.treatmentLogsService.createTreatmentLog(createTreatmentLogDto);
  }

  @Get()
  findAll(
    @Query('treatmentPlanId', new ParseIntPipe({ optional: true }))
    treatmentPlanId?: number,
    @Query('appointmentId', new ParseIntPipe({ optional: true }))
    appointmentId?: number,
  ) {
    return this.treatmentLogsService.findAllTreatmentLog({
      treatmentPlanId,
      appointmentId,
    });
  }

  @Get(':id')
  findOne(@Param('id', ParseIntPipe) id: number) {
    return this.treatmentLogsService.findOneTreatmentLog(id);
  }

  @Patch(':id')
  update(@Param('id', ParseIntPipe) id: number, @Body() updateTreatmentLogDto: UpdateTreatmentLogDto) {
    return this.treatmentLogsService.updateTreatmentLog(id, updateTreatmentLogDto);
  }


  @Delete(':id')
  remove(@Param('id', ParseIntPipe) id: number) {
    return this.treatmentLogsService.removeTreatmentLog(id);
  }
}
