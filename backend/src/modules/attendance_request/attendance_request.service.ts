/* eslint-disable prettier/prettier */
import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { CreateAttendanceRequestDto } from './dto/create-attendance_request.dto';
import { AttendanceRequestRepository } from './repository/attendance_request.repository';

@Injectable()
export class AttendanceRequestService {
  constructor(private attendanceRequestRepository: AttendanceRequestRepository) { }

  createRequest(data: CreateAttendanceRequestDto, userId: number) {
    return this.attendanceRequestRepository.createRequest(data, userId);
  }

  getMyRequests(userId: number) {
    return this.attendanceRequestRepository.getMyRequests(userId);
  }

  getAllRequests() {
    return this.attendanceRequestRepository.getAllRequests();
  }

  async approve(id: number, adminId: number) {
    const existingRequest = await this.attendanceRequestRepository.findById(id);
    if (!existingRequest) {
      throw new NotFoundException('Attendance request not found');
    }
    if (existingRequest.status !== 'Pending') {
      throw new BadRequestException('Request already processed');
    }

    return this.attendanceRequestRepository.approveRequest(id, adminId);
  }

  async reject(id: number, adminId: number) {
    const existingRequest = await this.attendanceRequestRepository.findById(id);
    if (!existingRequest) {
      throw new NotFoundException('Attendance request not found');
    }
    if (existingRequest.status !== 'Pending') {
      throw new BadRequestException('Request already processed');
    }
    return this.attendanceRequestRepository.rejectRequest(id, adminId);
  }

  async remove(id: number) {
    const existingRequest = await this.attendanceRequestRepository.findById(id);
    if (!existingRequest) {
      throw new NotFoundException('Attendance request not found');
    }
    if (existingRequest.status !== 'Pending') {
      throw new BadRequestException('Request already processed');
    }
    return this.attendanceRequestRepository.deleteRequest(id);
  }
}
