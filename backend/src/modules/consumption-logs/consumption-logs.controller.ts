import { Controller, Get, Post, Body, Patch, Param, Delete } from '@nestjs/common';
import { ConsumptionLogsService } from './consumption-logs.service';
import { CreateConsumptionLogDto } from './dto/create-consumption-log.dto';
import { UpdateConsumptionLogDto } from './dto/update-consumption-log.dto';

@Controller('consumption-logs')
export class ConsumptionLogsController {
  constructor(private readonly consumptionLogsService: ConsumptionLogsService) {}

  @Post()
  create(@Body() createConsumptionLogDto: CreateConsumptionLogDto) {
    return this.consumptionLogsService.create(createConsumptionLogDto);
  }

  @Get()
  findAll() {
    return this.consumptionLogsService.findAll();
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.consumptionLogsService.findOne(+id);
  }

  @Patch(':id')
  update(@Param('id') id: string, @Body() updateConsumptionLogDto: UpdateConsumptionLogDto) {
    return this.consumptionLogsService.update(+id, updateConsumptionLogDto);
  }

  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.consumptionLogsService.remove(+id);
  }
}
