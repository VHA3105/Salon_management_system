/* eslint-disable prettier/prettier */
import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { CreateAppointmentDto } from './dto/create-appointment.dto';
import { UpdateAppointmentDto } from './dto/update-appointment.dto';
import { PrismaService } from '../../database/prisma.service';

@Injectable()
export class AppointmentsService {
  constructor(private prisma: PrismaService) { }

  async createAppointment(data: CreateAppointmentDto) {
    if (new Date(data.startTime) >= new Date(data.endTime)) {
      throw new BadRequestException('Invalid appointment time: startTime must be before endTime');
    }
    const appointment = await this.prisma.appointment.create({
      data: { ...data, status: 'pending' },
    });
    return appointment;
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
    const appointments = await this.prisma.appointment.findMany({
      include: {
        service: { select: { name: true, price: true } },
        customer: { select: { name: true } },
        ktv: { select: { name: true } },
      },
    });
    return appointments;
  }

  async getAppointmentById(id: number) {
    const appointment = await this.prisma.appointment.findUnique({
      where: { id },
    });
    return appointment;
  }
}
