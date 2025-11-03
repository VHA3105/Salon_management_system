/* eslint-disable prettier/prettier */
import { Controller, Get, Post, Body, Patch, Param, Delete } from '@nestjs/common';
import { AttendanceRequestService } from './attendance_request.service';
import { CreateAttendanceRequestDto } from './dto/create-attendance_request.dto';

@Controller('attendance-request')
export class AttendanceRequestController {
  constructor(private readonly attendanceRequestService: AttendanceRequestService) { }

  @Post()
  create(@Body() data: CreateAttendanceRequestDto) {
    return this.attendanceRequestService.createRequest(data, data.userId);
  }

  @Get()
  getAllRequests() {
    return this.attendanceRequestService.getAllRequests();
  }

  @Get('user/:id')
  getMyRequests(@Param('id') id: string) {
    return this.attendanceRequestService.getMyRequests(+id);
  }

  @Patch(':id/approve')
  approve(@Param('id') id: string, @Body('adminId') adminId: number) {
    return this.attendanceRequestService.approve(+id, adminId);
  }

  @Patch(':id/reject')
  reject(@Param('id') id: string, @Body('adminId') adminId: number) {
    return this.attendanceRequestService.reject(+id, adminId);
  }

  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.attendanceRequestService.remove(+id);
  }
}
