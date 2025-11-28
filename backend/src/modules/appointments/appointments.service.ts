/* eslint-disable prettier/prettier */
import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { CreateAppointmentDto } from './dto/create-appointment.dto';
import { UpdateAppointmentDto } from './dto/update-appointment.dto';
import { PrismaService } from '../../database/prisma.service';

@Injectable()
export class AppointmentsService {
  constructor(private prisma: PrismaService) { }

async createAppointment(data: CreateAppointmentDto) {
  console.log('🛠 Service: createAppointment called with:', data);
  
  if (new Date(data.startTime) >= new Date(data.endTime)) {
    console.log('❌ Validation failed: startTime >= endTime');
    throw new BadRequestException('Invalid appointment time: startTime must be before endTime');
  }
  
  try {
    console.log('🗄 Attempting to create in database...');
    const appointment = await this.prisma.appointment.create({
      data: { ...data, status: 'pending' },
    });
    console.log('✅ Appointment created successfully:', appointment);
    return appointment;
  } catch (error) {
    console.error('❌ Database error:', error);
    throw new BadRequestException('Failed to create appointment: ' + error.message);
  }
}

  async confirmAppointment(id: number) {
    const existing = await this.prisma.appointment.findUnique({ where: { id } });
    if (!existing) throw new NotFoundException('Appointment not found');
    const appointment = await this.prisma.appointment.update({
      where: { id },
      data: { status: 'confirmed' },
    });
    return appointment;
  }

  async checkinAppointment(id: number, checkInTime: string) {
    const existing = await this.prisma.appointment.findUnique({ where: { id } });
    if (!existing) throw new NotFoundException('Appointment not found');
    checkInTime = new Date(checkInTime).toISOString();
    const appointment = await this.prisma.appointment.update({
      where: { id },
      data: { checkInTime, status: 'checked-in' },
    });
    return appointment;
  }

  async checkoutAppointment(id: number, checkOutTime: string) {
    const existing = await this.prisma.appointment.findUnique({ where: { id } });
    if (!existing) throw new NotFoundException('Appointment not found');
    checkOutTime = new Date(checkOutTime).toISOString();
    const appointment = await this.prisma.appointment.update({
      where: { id },
      data: { checkOutTime, status: 'completed' },
    });
    return appointment;
  }

  async cancelAppointment(id: number) {
    const existing = await this.prisma.appointment.findUnique({ where: { id } });
    if (!existing) throw new NotFoundException('Appointment not found');
    const appointment = await this.prisma.appointment.update({
      where: { id },
      data: { status: 'canceled' },
    });
    return appointment;
  }

 async getAllAppointments() {
  console.log('🔄 Getting all appointments...');
  try {
    const appointments = await this.prisma.appointment.findMany({
      include: {
        service: { 
          select: { 
            id: true,        // THÊM ID
            name: true, 
            price: true 
          } 
        },
        customer: { 
          select: { 
            id: true,        // THÊM ID
            name: true 
          } 
        },
        ktv: { 
          select: { 
            id: true,        // THÊM ID
            name: true 
          } 
        },
      },
    });
    console.log(`✅ Found ${appointments.length} appointments:`, appointments);
    return appointments;
  } catch (error) {
    console.error('❌ Error getting appointments:', error);
    throw error;
  }
}

  async getAppointmentById(id: number) {
    const appointment = await this.prisma.appointment.findUnique({
      where: { id },
    });
    return appointment;
  }
}
