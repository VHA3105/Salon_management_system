import { Injectable } from '@nestjs/common';
import { CreateConsumptionLogDto } from './dto/create-consumption-log.dto';
import { UpdateConsumptionLogDto } from './dto/update-consumption-log.dto';

@Injectable()
export class ConsumptionLogsService {
  create(createConsumptionLogDto: CreateConsumptionLogDto) {
    return 'This action adds a new consumptionLog';
  }

  findAll() {
    return `This action returns all consumptionLogs`;
  }

  findOne(id: number) {
    return `This action returns a #${id} consumptionLog`;
  }

  update(id: number, updateConsumptionLogDto: UpdateConsumptionLogDto) {
    return `This action updates a #${id} consumptionLog`;
  }

  remove(id: number) {
    return `This action removes a #${id} consumptionLog`;
  }
}
