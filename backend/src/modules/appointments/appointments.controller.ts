/* eslint-disable prettier/prettier */
import { Controller, Get, Post, Body, Patch, Param, Delete } from '@nestjs/common';
import { AppointmentsService } from './appointments.service';
import { CreateAppointmentDto } from './dto/create-appointment.dto';
import { UpdateAppointmentDto } from './dto/update-appointment.dto';

@Controller('appointments')
export class AppointmentsController {
  constructor(private readonly appointmentsService: AppointmentsService) { }

  @Post()
  create(@Body() createAppointmentDto: CreateAppointmentDto) {
    return this.appointmentsService.createAppointment(createAppointmentDto);
  }

  @Get()
  findAll() {
    return this.appointmentsService.getAllAppointments();
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.appointmentsService.getAppointmentById(+id);
  }

  @Patch(':id/confirm')
  confirm(@Param('id') id: string) {
    return this.appointmentsService.confirmAppointment(+id);
  }

  @Patch(':id/checkin')
  checkin(@Param('id') id: string, @Body('checkInTime') checkInTime: string) {
    return this.appointmentsService.checkinAppointment(+id, checkInTime);
  }

  @Patch(':id/checkout')
  checkout(@Param('id') id: string, @Body('checkOutTime') checkOutTime: string) {
    return this.appointmentsService.checkoutAppointment(+id, checkOutTime);
  }

  @Patch(':id/cancel')
  cancel(@Param('id') id: string) {
    return this.appointmentsService.cancelAppointment(+id);
  }
}
