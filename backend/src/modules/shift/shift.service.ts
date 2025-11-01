/* eslint-disable prettier/prettier */
import { Injectable } from '@nestjs/common';
import { CreateShiftDto } from './dto/create-shift.dto';
import { UpdateShiftDto } from './dto/update-shift.dto';
import { ShiftRepository } from './repository/shift.repository';

@Injectable()
export class ShiftService {
  constructor(private readonly shiftRepository: ShiftRepository) { }

  create(createShiftDto: CreateShiftDto) {
    return this.shiftRepository.create(createShiftDto);
  }

  findAll() {
    return this.shiftRepository.findAll();
  }

  findOne(id: number) {
    return this.shiftRepository.findOne(id);
  }

  update(id: number, updateShiftDto: UpdateShiftDto) {
    return this.shiftRepository.update(id, updateShiftDto);
  }

  remove(id: number) {
    return this.shiftRepository.remove(id);
  }
}
