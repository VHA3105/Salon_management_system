/* eslint-disable prettier/prettier */
import { ConflictException, Injectable, NotFoundException } from '@nestjs/common';
import { CreateTimeLogDto } from './dto/create-time-log.dto';
import { UpdateTimeLogDto } from './dto/update-time-log.dto';
import { TimeLogRepository } from './repository/time-log.repository';
import { ShiftRepository } from '../shift/repository/shift.repository';
import * as QRCode from 'qrcode';

@Injectable()
export class TimeLogsService {
  constructor(private readonly timeLogRepository: TimeLogRepository, private readonly shiftRepository: ShiftRepository) { }

  async checkin(userId: number, shiftId: number) {
    const shift = await this.shiftRepository.findOne(shiftId);
    if (!shift) {
      throw new NotFoundException(`Shift with ID ${shiftId} not found.`);
    }
    const existingLog = await this.timeLogRepository.findToDayByuserAndShift(userId, shiftId);
    if (existingLog) {
      throw new ConflictException('User has already checked in today.');
    }


    return this.timeLogRepository.createLog(userId, shiftId);
  }

  async checkout(userId: number, shiftId: number) {
    const checkoutLog = await this.timeLogRepository.findToDayByuserAndShift(userId, shiftId);
    if (!checkoutLog) throw new NotFoundException('No check-in found for today');
    if (checkoutLog?.checkOutTimeShift) {
      throw new ConflictException('User has already checked out today.');
    }
    return this.timeLogRepository.updateCheckout(checkoutLog.id, shiftId);
  }

  getMyLogs(userId: number, fromDate: Date, toDate: Date) {
    if (fromDate > toDate) {
      throw new ConflictException('From date must be earlier than to date.');
    }
    return this.timeLogRepository.findLogByUser(userId, fromDate, toDate);
  }

  getAllLogs(filters?: Record<string, any>) {
    return this.timeLogRepository.findAll(filters);
  }

  async updateLog(id: number, updateTimeLogDto: UpdateTimeLogDto) {
    const existingLog = await this.timeLogRepository.findById(id);
    if (!existingLog) {
      throw new NotFoundException(`Time log with ID ${id} not found.`);
    }
    return this.timeLogRepository.updateLog(id, updateTimeLogDto);
  }

  async deleteLog(id: number) {
    const existingLog = await this.timeLogRepository.findById(id);
    if (!existingLog) {
      throw new NotFoundException(`Time log with ID ${id} not found.`);
    }
    return this.timeLogRepository.deleteLog(id);
  }

  generateQrForShift(shiftId: number) {
    const url = `${process.env.BASE_URL}/api/time-logs/checkin?shiftId=${shiftId}`;
    return QRCode.toDataURL(url);
  }

}
