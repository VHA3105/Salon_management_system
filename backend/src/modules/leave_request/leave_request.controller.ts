/* eslint-disable prettier/prettier */
import { Controller, Post, Get, Param, Body, Patch, UseGuards, Req } from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';
import { Roles } from '../../common/decorators/roles.decorator';
import { RolesGuard } from '../../common/guards/roles.guard';
import { LeaveRequestService } from './leave_request.service';
import { CreateLeaveRequestDto } from './dto/create-leave_request.dto';
import { UpdateLeaveRequestDto } from './dto/update-leave_request.dto';

@UseGuards(AuthGuard('jwt'), RolesGuard) // apply guards to all routes in controller
@Controller('leave-request')
export class LeaveRequestController {
  constructor(private readonly leaveRequestService: LeaveRequestService) { }

  @Post()
  @Roles('employee', 'manager') // who can create
  create(@Body() dto: CreateLeaveRequestDto, @Req() req: any) {
    return this.leaveRequestService.createRequest(dto, req.user.id);
  }

  @Get()
  @Roles('manager', 'hr') // list all only for managers/HR
  findAll() {
    return this.leaveRequestService.findAllRequests();
  }

  @Get(':id')
  @Roles('manager', 'hr', 'employee') // allow employee to view their own in service check (optionally)
  findOne(@Param('id') id: string) {
    return this.leaveRequestService.findRequestById(+id);
  }

  @Patch(':id')
  @Roles('manager', 'hr') // only approvers can update status
  update(@Param('id') id: string, @Body() dto: UpdateLeaveRequestDto) {
    return this.leaveRequestService.updateRequest(+id, dto);
  }
}
