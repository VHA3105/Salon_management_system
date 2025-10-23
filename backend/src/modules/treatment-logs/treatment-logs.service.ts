import { Injectable } from '@nestjs/common';
import { CreateTreatmentLogDto } from './dto/create-treatment-log.dto';
import { UpdateTreatmentLogDto } from './dto/update-treatment-log.dto';

@Injectable()
export class TreatmentLogsService {
  create(createTreatmentLogDto: CreateTreatmentLogDto) {
    return 'This action adds a new treatmentLog';
  }

  findAll() {
    return `This action returns all treatmentLogs`;
  }

  findOne(id: number) {
    return `This action returns a #${id} treatmentLog`;
  }

  update(id: number, updateTreatmentLogDto: UpdateTreatmentLogDto) {
    return `This action updates a #${id} treatmentLog`;
  }

  remove(id: number) {
    return `This action removes a #${id} treatmentLog`;
  }
}
