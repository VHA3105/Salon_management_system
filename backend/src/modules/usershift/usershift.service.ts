/* eslint-disable prettier/prettier */
import { Injectable, BadRequestException } from '@nestjs/common';
import { CreateUsershiftDto } from './dto/create-usershift.dto';
import { UpdateUsershiftDto } from './dto/update-usershift.dto';
import { UserShiftRepository } from './repository/usershift.repository';

@Injectable()
export class UsershiftService {
  constructor(private readonly userShiftRepository: UserShiftRepository) { }

  async create(data: CreateUsershiftDto) {
    if (!data.dayApply) {
      throw new BadRequestException('dayApply is required');
    }

    // convert to Date and validate
    const day: Date = typeof data.dayApply === 'string' ? new Date(data.dayApply) : (data.dayApply as Date);
    if (isNaN(day.getTime())) {
      throw new BadRequestException('dayApply is not a valid date');
    }

    const existed = await this.userShiftRepository.findUserByDate(data.userId, day);
    if (existed) {
      throw new Error('User shift already exists for this date');
    }

    // pass payload with Date type for dayApply
    const payload = { ...data, dayApply: day } as any;
    return this.userShiftRepository.create(payload);
  }

  findAll() {
    return this.userShiftRepository.findAll();
  }

  findUserId(id: number) {
    return this.userShiftRepository.findUserId(id);
  }

  findShiftId(id: number) {
    return this.userShiftRepository.findShiftId(id);
  }

  updateUserId(id: number, updateUsershiftDto: UpdateUsershiftDto) {
    return this.userShiftRepository.updateUserId(id, updateUsershiftDto);
  }

  updateShiftId(id: number, updateUsershiftDto: UpdateUsershiftDto) {
    return this.userShiftRepository.updateShiftId(id, updateUsershiftDto);
  }

  removeUserId(userId: number) {
    return this.userShiftRepository.removeUserId(userId);
  }

  removeShiftId(shiftId: number) {
    return this.userShiftRepository.removeByShiftId(shiftId);
  }
}
