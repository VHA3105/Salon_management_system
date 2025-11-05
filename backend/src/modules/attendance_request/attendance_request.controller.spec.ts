import { Test, TestingModule } from '@nestjs/testing';
import { AttendanceRequestController } from './attendance_request.controller';
import { AttendanceRequestService } from './attendance_request.service';
import { CreateAttendanceRequestDto } from './dto/create-attendance_request.dto';

describe('AttendanceRequestController', () => {
  let controller: AttendanceRequestController;
  const serviceMock = {
    createRequest: jest.fn(),
    getMyRequests: jest.fn(),
    getAllRequests: jest.fn(),
    approve: jest.fn(),
    reject: jest.fn(),
    remove: jest.fn(),
  };

  beforeEach(async () => {
    jest.clearAllMocks();
    const module: TestingModule = await Test.createTestingModule({
      controllers: [AttendanceRequestController],
      providers: [{ provide: AttendanceRequestService, useValue: serviceMock }],
    }).compile();

    controller = module.get<AttendanceRequestController>(AttendanceRequestController);
  });

  it('create should call service.createRequest and return result', async () => {
    const dto: CreateAttendanceRequestDto = { userId: 3, typeRequest: 'late' } as any;
    const req = { user: { id: 3 } } as any; // <-- thêm mock req với user
    serviceMock.createRequest.mockResolvedValue({ id: 11, ...dto });

    await expect(controller.create(dto, req)).resolves.toEqual({ id: 11, ...dto });
    expect(serviceMock.createRequest).toHaveBeenCalledWith(dto, req.user.id);
  });

  it('getAllRequests should call service.getAllRequests', async () => {
    serviceMock.getAllRequests.mockResolvedValue([]);
    await expect(controller.getAllRequests()).resolves.toEqual([]);
    expect(serviceMock.getAllRequests).toHaveBeenCalled();
  });

  it('getMyRequests should call service.getMyRequests with numeric id', async () => {
    serviceMock.getMyRequests.mockResolvedValue([{ id: 20, userId: 4 }]);
    await expect(controller.getMyRequests('4')).resolves.toEqual([{ id: 20, userId: 4 }]);
    expect(serviceMock.getMyRequests).toHaveBeenCalledWith(4);
  });

  it('approve should call service.approve with numeric id and adminId', async () => {
    serviceMock.approve.mockResolvedValue({ id: 30, status: 'approved' });
    await expect(controller.approve('30', 55)).resolves.toEqual({ id: 30, status: 'approved' });
    expect(serviceMock.approve).toHaveBeenCalledWith(30, 55);
  });

  it('reject should call service.reject with numeric id and adminId', async () => {
    serviceMock.reject.mockResolvedValue({ id: 31, status: 'rejected' });
    await expect(controller.reject('31', 56)).resolves.toEqual({ id: 31, status: 'rejected' });
    expect(serviceMock.reject).toHaveBeenCalledWith(31, 56);
  });

  it('remove should call service.remove with numeric id', async () => {
    serviceMock.remove.mockResolvedValue({ id: 40 });
    await expect(controller.remove('40')).resolves.toEqual({ id: 40 });
    expect(serviceMock.remove).toHaveBeenCalledWith(40);
  });
});
