/* eslint-disable prettier/prettier */
import { Injectable } from '@nestjs/common';
import { CreateLeaveRequestDto } from './dto/create-leave_request.dto';
import { UpdateLeaveRequestDto } from './dto/update-leave_request.dto';
import { LeaveRequestRepository } from './repository/leave_request.repository';

@Injectable()
export class LeaveRequestService {
  constructor(private readonly leaveRequestRepository: LeaveRequestRepository) { }

  async createRequest(data: CreateLeaveRequestDto, userId: number) {
    const existingRequest = await this.leaveRequestRepository.findByUseranDate(
      userId,
      data.startDate,
      data.endDate,
    );

    if (existingRequest) {
      throw new Error('Leave request already exists for the given dates.');
    }
    return this.leaveRequestRepository.createRequest({ ...data, userId });
  }

  async findAllRequests() {
    return this.leaveRequestRepository.findAll();
  }

  async findRequestById(id: number) {
    return this.leaveRequestRepository.findById(id);
  }

  async updateRequest(id: number, data: UpdateLeaveRequestDto) {
    return this.leaveRequestRepository.updateStatus(id, data);
  }
}
