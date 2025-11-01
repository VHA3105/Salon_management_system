/* eslint-disable prettier/prettier */
import { Injectable } from '@nestjs/common';
import { CreateUsershiftDto } from './dto/create-usershift.dto';
import { UpdateUsershiftDto } from './dto/update-usershift.dto';
import { UserShiftRepository } from './repository/usershift.repository';

@Injectable()
export class UsershiftService {
  constructor(private readonly userShiftRepository: UserShiftRepository) { }

  async create(data: CreateUsershiftDto) {
    if (!data.DayApply) {
      throw new Error('DayApply is required');
    }
    const existed = await this.userShiftRepository.findUserByDate(data.userId, data.DayApply);
    if (existed) {
      throw new Error('User shift already exists for this date');
    }
    return this.userShiftRepository.create(data);
  }

  findAll() {
    return this.userShiftRepository.findAll();
  }

  findOne(id: number) {
    return this.userShiftRepository.findOne(id);
  }

  update(id: number, updateUsershiftDto: UpdateUsershiftDto) {
    return this.userShiftRepository.update(id, updateUsershiftDto);
  }

  remove(id: number) {
    return this.userShiftRepository.remove(id);
  }
}
