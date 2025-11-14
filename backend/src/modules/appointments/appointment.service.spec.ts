import { Test, TestingModule } from '@nestjs/testing';
import { BadRequestException, NotFoundException } from '@nestjs/common';
import { AppointmentsService } from './appointments.service';
import { PrismaService } from '../../database/prisma.service';
import { CreateAppointmentDto } from './dto/create-appointment.dto';

describe('AppointmentsService', () => {
  let service: AppointmentsService;

  const prismaMock = {
    appointment: {
      create: jest.fn(),
      findUnique: jest.fn(),
      update: jest.fn(),
      findMany: jest.fn(),
    },
  };

  beforeEach(async () => {
    jest.clearAllMocks();
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        AppointmentsService,
        { provide: PrismaService, useValue: prismaMock },
      ],
    }).compile();

    service = module.get<AppointmentsService>(AppointmentsService);
  });

  describe('createAppointment', () => {
    it('should create appointment when startTime is before endTime', async () => {
      const dto: CreateAppointmentDto = {
        customerId: 1,
        serviceId: 2,
        ktvId: 3,
        startTime: '2025-11-15T10:00:00Z',
        endTime: '2025-11-15T11:00:00Z',
      } as any;

      prismaMock.appointment.create.mockResolvedValue({
        id: 1,
        ...dto,
        status: 'pending',
      });

      const result = await service.createAppointment(dto);

      expect(prismaMock.appointment.create).toHaveBeenCalledWith({
        data: { ...dto, status: 'pending' },
      });
      expect(result).toEqual({ id: 1, ...dto, status: 'pending' });
    });

    it('should throw BadRequestException when startTime >= endTime', async () => {
      const dto: CreateAppointmentDto = {
        customerId: 1,
        serviceId: 2,
        ktvId: 3,
        startTime: '2025-11-15T11:00:00Z',
        endTime: '2025-11-15T10:00:00Z', // endTime before startTime
      } as any;

      await expect(service.createAppointment(dto)).rejects.toThrow(BadRequestException);
      expect(prismaMock.appointment.create).not.toHaveBeenCalled();
    });
  });

  describe('confirmAppointment', () => {
    it('should confirm appointment when it exists', async () => {
      const appointmentId = 1;
      const existingAppt = { id: 1, status: 'pending' };
      const confirmedAppt = { id: 1, status: 'confirmed' };

      prismaMock.appointment.findUnique.mockResolvedValue(existingAppt);
      prismaMock.appointment.update.mockResolvedValue(confirmedAppt);

      const result = await service.confirmAppointment(appointmentId);

      expect(prismaMock.appointment.findUnique).toHaveBeenCalledWith({ where: { id: appointmentId } });
      expect(prismaMock.appointment.update).toHaveBeenCalledWith({
        where: { id: appointmentId },
        data: { status: 'confirmed' },
      });
      expect(result).toEqual(confirmedAppt);
    });

    it('should throw NotFoundException when appointment does not exist', async () => {
      prismaMock.appointment.findUnique.mockResolvedValue(null);

      await expect(service.confirmAppointment(999)).rejects.toThrow(NotFoundException);
      expect(prismaMock.appointment.update).not.toHaveBeenCalled();
    });
  });

  describe('checkinAppointment', () => {
    it('should checkin appointment when it exists', async () => {
      const appointmentId = 1;
      const checkInTime = '2025-11-15T10:05:00Z';
      const existingAppt = { id: 1, status: 'confirmed' };
      const checkedInAppt = { id: 1, status: 'checked-in', checkInTime: new Date(checkInTime).toISOString() };

      prismaMock.appointment.findUnique.mockResolvedValue(existingAppt);
      prismaMock.appointment.update.mockResolvedValue(checkedInAppt);

      const result = await service.checkinAppointment(appointmentId, checkInTime);

      expect(prismaMock.appointment.update).toHaveBeenCalledWith({
        where: { id: appointmentId },
        data: {
          checkInTime: new Date(checkInTime).toISOString(),
          status: 'checked-in'
        },
      });
      expect(result).toEqual(checkedInAppt);
    });

    it('should throw NotFoundException when appointment does not exist', async () => {
      prismaMock.appointment.findUnique.mockResolvedValue(null);

      await expect(service.checkinAppointment(999, '2025-11-15T10:05:00Z')).rejects.toThrow(NotFoundException);
      expect(prismaMock.appointment.update).not.toHaveBeenCalled();
    });
  });

  describe('checkoutAppointment', () => {
    it('should checkout appointment when it exists', async () => {
      const appointmentId = 1;
      const checkOutTime = '2025-11-15T11:05:00Z';
      const existingAppt = { id: 1, status: 'checked-in' };
      const checkedOutAppt = { id: 1, status: 'completed', checkOutTime: new Date(checkOutTime).toISOString() };

      prismaMock.appointment.findUnique.mockResolvedValue(existingAppt);
      prismaMock.appointment.update.mockResolvedValue(checkedOutAppt);

      const result = await service.checkoutAppointment(appointmentId, checkOutTime);

      expect(prismaMock.appointment.update).toHaveBeenCalledWith({
        where: { id: appointmentId },
        data: {
          checkOutTime: new Date(checkOutTime).toISOString(),
          status: 'completed'
        },
      });
      expect(result).toEqual(checkedOutAppt);
    });

    it('should throw NotFoundException when appointment does not exist', async () => {
      prismaMock.appointment.findUnique.mockResolvedValue(null);

      await expect(service.checkoutAppointment(999, '2025-11-15T11:05:00Z')).rejects.toThrow(NotFoundException);
      expect(prismaMock.appointment.update).not.toHaveBeenCalled();
    });
  });

  describe('cancelAppointment', () => {
    it('should cancel appointment when it exists', async () => {
      const appointmentId = 1;
      const existingAppt = { id: 1, status: 'pending' };
      const canceledAppt = { id: 1, status: 'canceled' };

      prismaMock.appointment.findUnique.mockResolvedValue(existingAppt);
      prismaMock.appointment.update.mockResolvedValue(canceledAppt);

      const result = await service.cancelAppointment(appointmentId);

      expect(prismaMock.appointment.update).toHaveBeenCalledWith({
        where: { id: appointmentId },
        data: { status: 'canceled' },
      });
      expect(result).toEqual(canceledAppt);
    });

    it('should throw NotFoundException when appointment does not exist', async () => {
      prismaMock.appointment.findUnique.mockResolvedValue(null);

      await expect(service.cancelAppointment(999)).rejects.toThrow(NotFoundException);
      expect(prismaMock.appointment.update).not.toHaveBeenCalled();
    });
  });

  describe('getAllAppointments', () => {
    it('should return all appointments with includes', async () => {
      const appointments = [
        {
          id: 1,
          service: { name: 'Haircut', price: 50000 },
          customer: { name: 'John Doe' },
          ktv: { name: 'Jane Smith' },
        },
      ];

      prismaMock.appointment.findMany.mockResolvedValue(appointments);

      const result = await service.getAllAppointments();

      expect(prismaMock.appointment.findMany).toHaveBeenCalledWith({
        include: {
          service: { select: { name: true, price: true } },
          customer: { select: { name: true } },
          ktv: { select: { name: true } },
        },
      });
      expect(result).toEqual(appointments);
    });
  });

  describe('getAppointmentById', () => {
    it('should return appointment by id', async () => {
      const appointment = { id: 1, status: 'confirmed' };
      prismaMock.appointment.findUnique.mockResolvedValue(appointment);

      const result = await service.getAppointmentById(1);

      expect(prismaMock.appointment.findUnique).toHaveBeenCalledWith({ where: { id: 1 } });
      expect(result).toEqual(appointment);
    });

    it('should return null when appointment not found', async () => {
      prismaMock.appointment.findUnique.mockResolvedValue(null);

      const result = await service.getAppointmentById(999);

      expect(result).toBeNull();
    });
  });
});
