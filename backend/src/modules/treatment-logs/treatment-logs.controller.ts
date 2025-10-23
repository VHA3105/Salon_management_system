import { Controller, Get, Post, Body, Patch, Param, Delete } from '@nestjs/common';
import { TreatmentLogsService } from './treatment-logs.service';
import { CreateTreatmentLogDto } from './dto/create-treatment-log.dto';
import { UpdateTreatmentLogDto } from './dto/update-treatment-log.dto';

@Controller('treatment-logs')
export class TreatmentLogsController {
  constructor(private readonly treatmentLogsService: TreatmentLogsService) {}

  @Post()
  create(@Body() createTreatmentLogDto: CreateTreatmentLogDto) {
    return this.treatmentLogsService.create(createTreatmentLogDto);
  }

  @Get()
  findAll() {
    return this.treatmentLogsService.findAll();
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.treatmentLogsService.findOne(+id);
  }

  @Patch(':id')
  update(@Param('id') id: string, @Body() updateTreatmentLogDto: UpdateTreatmentLogDto) {
    return this.treatmentLogsService.update(+id, updateTreatmentLogDto);
  }

  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.treatmentLogsService.remove(+id);
  }
}
