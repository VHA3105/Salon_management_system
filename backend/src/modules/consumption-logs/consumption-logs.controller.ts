/* eslint-disable prettier/prettier */
import { Controller, Get, Body, Patch, Param, Delete, ParseIntPipe } from '@nestjs/common';
import { ConsumptionLogsService } from './consumption-logs.service';
import { UpdateConsumptionLogDto } from './dto/update-consumption-log.dto';

@Controller('consumption-logs')
export class ConsumptionLogsController {
  constructor(private readonly consumptionLogsService: ConsumptionLogsService) { }

  @Patch(':id')
  update(@Param('id', ParseIntPipe) id: number, @Body() updateConsumptionLogDto: UpdateConsumptionLogDto) {
    return this.consumptionLogsService.update(id, updateConsumptionLogDto);
  }

  @Delete(':id')
  remove(@Param('id', ParseIntPipe) id: number) {
    return this.consumptionLogsService.remove(id);
  }

  @Get('report/:productId/:startDate/:endDate')
  getConsumptionReport(
    @Param('productId', ParseIntPipe) productId: number,
    @Param('startDate') startDate: string,
    @Param('endDate') endDate: string,
  ) {
    return this.consumptionLogsService.getConsumptionReport(
      productId,
      new Date(startDate),
      new Date(endDate),
    );
  }
}
