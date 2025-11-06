/* eslint-disable prettier/prettier */
jest.mock('qrcode', () => ({ toDataURL: jest.fn() }));

import { Test, TestingModule } from '@nestjs/testing';
import { ConflictException, NotFoundException } from '@nestjs/common';
import * as QRCode from 'qrcode';
import { TimeLogsService } from './time-logs.service';
import { TimeLogRepository } from './repository/time-log.repository';
import { ShiftRepository } from '../shift/repository/shift.repository';

describe('TimeLogsService', () => {
    let service: TimeLogsService;

    const timeLogRepoMock = {
        findToDayByuserAndShift: jest.fn(),
        createLog: jest.fn(),
        updateCheckout: jest.fn(),
        findLogByUser: jest.fn(),
        findAll: jest.fn(),
        findById: jest.fn(),
        updateLog: jest.fn(),
        deleteLog: jest.fn(),
    };

    const shiftRepoMock = {
        findOne: jest.fn(),
    };

    beforeEach(async () => {
        jest.clearAllMocks();
        (QRCode as any).toDataURL.mockClear();

        const module: TestingModule = await Test.createTestingModule({
            providers: [
                TimeLogsService,
                { provide: TimeLogRepository, useValue: timeLogRepoMock },
                { provide: ShiftRepository, useValue: shiftRepoMock },
            ],
        }).compile();

        service = module.get<TimeLogsService>(TimeLogsService);
    });

    describe('checkin', () => {
        it('creates a log when shift exists and no existing log', async () => {
            shiftRepoMock.findOne.mockResolvedValue({ id: 2 });
            timeLogRepoMock.findToDayByuserAndShift.mockResolvedValue(null);
            timeLogRepoMock.createLog.mockResolvedValue({ id: 1, userId: 5, shiftId: 2 });

            const res = await service.checkin(5, 2);
            expect(shiftRepoMock.findOne).toHaveBeenCalledWith(2);
            expect(timeLogRepoMock.findToDayByuserAndShift).toHaveBeenCalledWith(5, 2);
            expect(timeLogRepoMock.createLog).toHaveBeenCalledWith(5, 2);
            expect(res).toEqual({ id: 1, userId: 5, shiftId: 2 });
        });

        it('throws NotFoundException when shift missing', async () => {
            shiftRepoMock.findOne.mockResolvedValue(null);
            await expect(service.checkin(1, 99)).rejects.toBeInstanceOf(NotFoundException);
            expect(timeLogRepoMock.createLog).not.toHaveBeenCalled();
        });

        it('throws ConflictException when already checked in today', async () => {
            shiftRepoMock.findOne.mockResolvedValue({ id: 2 });
            timeLogRepoMock.findToDayByuserAndShift.mockResolvedValue({ id: 10 });
            await expect(service.checkin(5, 2)).rejects.toBeInstanceOf(ConflictException);
            expect(timeLogRepoMock.createLog).not.toHaveBeenCalled();
        });
    });

    describe('checkout', () => {
        it('updates checkout when checkin exists and not checked out', async () => {
            timeLogRepoMock.findToDayByuserAndShift.mockResolvedValue({ id: 7, checkOutTimeShift: null });
            timeLogRepoMock.updateCheckout.mockResolvedValue({ id: 7, checkOutTimeShift: new Date() });

            const res = await service.checkout(3, 2);
            expect(timeLogRepoMock.findToDayByuserAndShift).toHaveBeenCalledWith(3, 2);
            expect(timeLogRepoMock.updateCheckout).toHaveBeenCalledWith(7, 2);
            expect(res).toHaveProperty('id', 7);
        });

        it('throws NotFoundException when no checkin found', async () => {
            timeLogRepoMock.findToDayByuserAndShift.mockResolvedValue(null);
            await expect(service.checkout(4, 2)).rejects.toBeInstanceOf(NotFoundException);
        });

        it('throws ConflictException when already checked out', async () => {
            timeLogRepoMock.findToDayByuserAndShift.mockResolvedValue({ id: 8, checkOutTimeShift: new Date() });
            await expect(service.checkout(4, 2)).rejects.toBeInstanceOf(ConflictException);
            expect(timeLogRepoMock.updateCheckout).not.toHaveBeenCalled();
        });
    });

    describe('getMyLogs', () => {
        it('throws when fromDate > toDate', () => {
            const from = new Date('2025-12-05');
            const to = new Date('2025-12-01');
            expect(() => service.getMyLogs(1, from, to)).toThrow(ConflictException);
        });

        it('calls repository when dates valid', async () => {
            const from = new Date('2025-11-01');
            const to = new Date('2025-11-10');
            timeLogRepoMock.findLogByUser.mockResolvedValue([{ id: 1 }]);
            const res = await service.getMyLogs(2, from, to);
            expect(timeLogRepoMock.findLogByUser).toHaveBeenCalledWith(2, from, to);
            expect(res).toEqual([{ id: 1 }]);
        });
    });

    describe('getAllLogs', () => {
        it('returns findAll result', async () => {
            timeLogRepoMock.findAll.mockResolvedValue([{ id: 11 }]);
            const res = await service.getAllLogs({ approved: true, userId: 5 });
            expect(timeLogRepoMock.findAll).toHaveBeenCalledWith({ approved: true, userId: 5 });
            expect(res).toEqual([{ id: 11 }]);
        });
    });

    describe('updateLog/deleteLog', () => {
        it('throws NotFoundException when update target missing', async () => {
            timeLogRepoMock.findById.mockResolvedValue(null);
            await expect(service.updateLog(99, { note: 'x' } as any)).rejects.toBeInstanceOf(NotFoundException);
            expect(timeLogRepoMock.updateLog).not.toHaveBeenCalled();
        });

        it('updates when exists', async () => {
            timeLogRepoMock.findById.mockResolvedValue({ id: 20 });
            timeLogRepoMock.updateLog.mockResolvedValue({ id: 20, note: 'ok' });
            const res = await service.updateLog(20, { note: 'ok' } as any);
            expect(timeLogRepoMock.updateLog).toHaveBeenCalledWith(20, { note: 'ok' });
            expect(res).toEqual({ id: 20, note: 'ok' });
        });

        it('throws NotFoundException when delete target missing', async () => {
            timeLogRepoMock.findById.mockResolvedValue(null);
            await expect(service.deleteLog(50)).rejects.toBeInstanceOf(NotFoundException);
            expect(timeLogRepoMock.deleteLog).not.toHaveBeenCalled();
        });

        it('deletes when exists', async () => {
            timeLogRepoMock.findById.mockResolvedValue({ id: 21 });
            timeLogRepoMock.deleteLog.mockResolvedValue({ id: 21 });
            const res = await service.deleteLog(21);
            expect(timeLogRepoMock.deleteLog).toHaveBeenCalledWith(21);
            expect(res).toEqual({ id: 21 });
        });
    });

    describe('generateQrForShift', () => {
        it('builds url and calls QRCode.toDataURL', async () => {
            (QRCode as any).toDataURL.mockResolvedValue('data:image/png;base64,FAKEPNG');
            process.env.BASE_URL = 'http://localhost:4000';
            const res = await service.generateQrForShift(123);
            expect((QRCode as any).toDataURL).toHaveBeenCalledWith('http://localhost:4000/api/time-logs/checkin?shiftId=123');
            expect(res).toEqual('data:image/png;base64,FAKEPNG');
        });
    });
});