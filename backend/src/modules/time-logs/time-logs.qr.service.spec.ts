/* eslint-disable prettier/prettier */
jest.mock('qrcode', () => ({ toDataURL: jest.fn() }));

import { Test, TestingModule } from '@nestjs/testing';
import * as QRCode from 'qrcode';
import { TimeLogsService } from './time-logs.service';
import { TimeLogRepository } from './repository/time-log.repository';
import { ShiftRepository } from '../shift/repository/shift.repository';

describe('TimeLogsService - QR generation', () => {
    let service: TimeLogsService;

    const timeLogRepoMock = {};
    const shiftRepoMock = {};

    beforeAll(() => {
        process.env.BASE_URL = 'http://localhost:4000';
    });

    beforeEach(async () => {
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

    it('generateQrForShift should call QRCode.toDataURL with correct URL and return data URL', async () => {
        (QRCode as any).toDataURL.mockResolvedValue('data:image/png;base64,FAKEPNG');
        const shiftId = 123;
        const expectedUrl = `${process.env.BASE_URL}/api/time-logs/checkin?shiftId=${shiftId}`;

        const res = await service.generateQrForShift(shiftId);

        expect((QRCode as any).toDataURL).toHaveBeenCalledWith(expectedUrl);
        expect(res).toEqual('data:image/png;base64,FAKEPNG');
    });
});