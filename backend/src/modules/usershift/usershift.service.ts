/* eslint-disable prettier/prettier */
import { Injectable, BadRequestException, NotFoundException } from '@nestjs/common';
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
    if (!id) {
      throw new NotFoundException('UserId is not found');
    }
    return this.userShiftRepository.findUserId(id);
  }

  findShiftId(id: number) {
    if (!id) {
      throw new NotFoundException('ShiftId is not found');
    }
    return this.userShiftRepository.findShiftId(id);
  }

  updateUserId(id: number, updateUsershiftDto: UpdateUsershiftDto) {
    if (!id) {
      throw new NotFoundException('UserId is not found');
    }
    return this.userShiftRepository.updateUserId(id, updateUsershiftDto);
  }

  updateShiftId(id: number, updateUsershiftDto: UpdateUsershiftDto) {
    if (!id) {
      throw new NotFoundException('ShiftId is not found');
    }
    return this.userShiftRepository.updateShiftId(id, updateUsershiftDto);
  }

  removeUserId(userId: number) {
    if (!userId) {
      throw new NotFoundException('UserId is not found');
    }
    return this.userShiftRepository.removeUserId(userId);
  }

  removeShiftId(shiftId: number) {
    if (!shiftId) {
      throw new NotFoundException('ShiftId is not found');
    }
    return this.userShiftRepository.removeByShiftId(shiftId);
  }
}
