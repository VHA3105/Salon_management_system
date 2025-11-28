/* eslint-disable prettier/prettier */
import { Controller, Get, Post, Body, Patch, Param, Delete } from '@nestjs/common';
import { AppointmentsService } from './appointments.service';
import { CreateAppointmentDto } from './dto/create-appointment.dto';
import { UpdateAppointmentDto } from './dto/update-appointment.dto';  

@Controller('appointments')
export class AppointmentsController {
  constructor(private readonly appointmentsService: AppointmentsService) { }

  @Post()
  async create(@Body() createAppointmentDto: CreateAppointmentDto) {
    console.log('📥 POST /appointments received:', createAppointmentDto);
    try {
      const result = await this.appointmentsService.createAppointment(createAppointmentDto);
      console.log('🎉 Appointment created successfully in controller');
      return result;
    } catch (error) {
      console.error('💥 Controller error during creation:', error);
      throw error;
    }
  }

  @Get()
  async findAll() {
    console.log('📥 GET /appointments received');
    return this.appointmentsService.getAllAppointments();
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    console.log(`📥 GET /appointments/${id} received`);
    return this.appointmentsService.getAppointmentById(+id);
  }

  @Patch(':id/confirm')
  confirm(@Param('id') id: string) {
    console.log(`📥 PATCH /appointments/${id}/confirm received`);
    return this.appointmentsService.confirmAppointment(+id);
  }

  @Patch(':id/checkin')
  checkin(@Param('id') id: string, @Body('checkInTime') checkInTime: string) {
    console.log(`📥 PATCH /appointments/${id}/checkin received with checkInTime:`, checkInTime);
    return this.appointmentsService.checkinAppointment(+id, checkInTime);
  }

  @Patch(':id/checkout')
  checkout(@Param('id') id: string, @Body('checkOutTime') checkOutTime: string) {
    console.log(`📥 PATCH /appointments/${id}/checkout received with checkOutTime:`, checkOutTime);
    return this.appointmentsService.checkoutAppointment(+id, checkOutTime);
  }

  @Patch(':id/cancel')
  cancel(@Param('id') id: string) {
    console.log(`📥 PATCH /appointments/${id}/cancel received`);
    return this.appointmentsService.cancelAppointment(+id);
  }
}