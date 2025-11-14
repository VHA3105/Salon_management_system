import { Test, TestingModule } from '@nestjs/testing';
import { TimeLogsController } from './time-logs.controller';
import { TimeLogsService } from './time-logs.service';

describe('TimeLogsController', () => {
    let controller: TimeLogsController;

    const serviceMock = {
        checkin: jest.fn(),
        checkout: jest.fn(),
        getAllLogs: jest.fn(),
        getMyLogs: jest.fn(),
        updateLog: jest.fn(),
        deleteLog: jest.fn(),
        generateQrForShift: jest.fn(),
    };

    beforeEach(async () => {
        jest.clearAllMocks();
        const module: TestingModule = await Test.createTestingModule({
            controllers: [TimeLogsController],
            providers: [{ provide: TimeLogsService, useValue: serviceMock }],
        }).compile();

        controller = module.get<TimeLogsController>(TimeLogsController);
    });

    it('checkin should call service.checkin with userId and shiftId (param)', async () => {
        const req = { user: { id: 7 } } as any;
        serviceMock.checkin.mockResolvedValue({ id: 1, userId: 7, shiftId: 2 });

        await expect(controller.checkin(2 as any, req)).resolves.toEqual({ id: 1, userId: 7, shiftId: 2 });
        expect(serviceMock.checkin).toHaveBeenCalledWith(7, 2);
    });

    it('checkout should call service.checkout with userId and shiftId (param)', async () => {
        const req = { user: { id: 8 } } as any;
        serviceMock.checkout.mockResolvedValue({ id: 2 });
        await expect(controller.checkout(2 as any, req)).resolves.toEqual({ id: 2 });
        expect(serviceMock.checkout).toHaveBeenCalledWith(8, 2);
    });

    it('findAll should forward query to service.getAllLogs', () => {
        const q = { approved: 'true', userId: '5' };
        serviceMock.getAllLogs.mockReturnValue([]);
        const res = controller.findAll(q);
        expect(serviceMock.getAllLogs).toHaveBeenCalledWith(q);
        expect(res).toEqual([]);
    });

    it('findMyLogs should call service.getMyLogs with parsed dates and userId', () => {
        const req = { user: { id: 9 } } as any;
        serviceMock.getMyLogs.mockReturnValue([]);
        const from = '2025-11-01';
        const to = '2025-11-10';
        controller.findMyLogs(from, to, req);
        expect(serviceMock.getMyLogs).toHaveBeenCalledWith(9, new Date(from), new Date(to));
    });

    it('update should call service.updateLog with numeric id', async () => {
        const dto = { note: 'x' } as any;
        serviceMock.updateLog.mockResolvedValue({ id: 3, note: 'x' });
        await expect(controller.update('3', dto)).resolves.toEqual({ id: 3, note: 'x' });
        expect(serviceMock.updateLog).toHaveBeenCalledWith(3, dto);
    });

    it('remove should call service.deleteLog with numeric id', async () => {
        serviceMock.deleteLog.mockResolvedValue({ id: 4 });
        await expect(controller.remove('4')).resolves.toEqual({ id: 4 });
        expect(serviceMock.deleteLog).toHaveBeenCalledWith(4);
    });

    it('generateQr should call service.generateQrForShift with shiftId param', async () => {
        serviceMock.generateQrForShift.mockResolvedValue('data:image/png;base64,XYZ');
        await expect(controller.generateQr(55 as any)).resolves.toEqual('data:image/png;base64,XYZ');
        expect(serviceMock.generateQrForShift).toHaveBeenCalledWith(55);
    });
});