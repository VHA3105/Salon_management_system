import { Test, TestingModule } from '@nestjs/testing';
import { TimeLogsController } from './time-logs.controller';
import { TimeLogsService } from './time-logs.service';

describe('TimeLogsController - QR endpoint', () => {
    let controller: TimeLogsController;

    const serviceMock = {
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

    it('generateQr should forward to service and return data URL', async () => {
        const expected = 'data:image/png;base64,CONTROLLER_FAKE';
        const shiftId = 55;
        serviceMock.generateQrForShift.mockResolvedValue(expected);

        const res = await controller.generateQr(shiftId);
        expect(serviceMock.generateQrForShift).toHaveBeenCalledWith(shiftId);
        expect(res).toEqual(expected);
    });
});