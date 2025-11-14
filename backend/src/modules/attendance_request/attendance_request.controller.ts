/* eslint-disable prettier/prettier */
import { Controller, Post, Get, Patch, Delete, Body, Param, UseGuards, Req } from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';
import { Roles } from '../../common/decorators/roles.decorator';
import { RolesGuard } from '../../common/guards/roles.guard';
import { AttendanceRequestService } from './attendance_request.service';
import { CreateAttendanceRequestDto } from './dto/create-attendance_request.dto';

@UseGuards(AuthGuard('jwt'), RolesGuard)
@Controller('attendance-request')
export class AttendanceRequestController {
  constructor(private readonly attendanceRequestService: AttendanceRequestService) { }

  @Post()
  @Roles('employee', 'ktv')
  create(@Body() dto: CreateAttendanceRequestDto, @Req() req: any) {
    return this.attendanceRequestService.createRequest(dto, req.user.id);
  }

  @Get()
  @Roles('manager', 'hr')
  getAllRequests() {
    return this.attendanceRequestService.getAllRequests();
  }

  @Get('user/:id')
  @Roles('employee', 'manager', 'hr')
  getMyRequests(@Param('id') id: string) {
    return this.attendanceRequestService.getMyRequests(+id);
  }

  @Patch(':id/approve')
  @Roles('manager', 'hr')
  approve(@Param('id') id: string, @Body('adminId') adminId: number) {
    return this.attendanceRequestService.approve(+id, adminId);
  }

  @Patch(':id/reject')
  @Roles('manager', 'hr')
  reject(@Param('id') id: string, @Body('adminId') adminId: number) {
    return this.attendanceRequestService.reject(+id, adminId);
  }

  @Delete(':id')
  @Roles('manager', 'hr')
  remove(@Param('id') id: string) {
    return this.attendanceRequestService.remove(+id);
  }
}
