/* eslint-disable prettier/prettier */
import { Test, TestingModule } from '@nestjs/testing';
import { LeaveRequestController } from './leave_request.controller';
import { LeaveRequestService } from './leave_request.service';
import { CreateLeaveRequestDto } from './dto/create-leave_request.dto';
import { UpdateLeaveRequestDto } from './dto/update-leave_request.dto';

describe('LeaveRequestController', () => {
  let controller: LeaveRequestController;
  const serviceMock = {
    createRequest: jest.fn(),
    findAllRequests: jest.fn(),
    findRequestById: jest.fn(),
    updateRequest: jest.fn(),
  };

  beforeEach(async () => {
    jest.clearAllMocks();
    const module: TestingModule = await Test.createTestingModule({
      controllers: [LeaveRequestController],
      providers: [{ provide: LeaveRequestService, useValue: serviceMock }],
    }).compile();

    controller = module.get<LeaveRequestController>(LeaveRequestController);
  });

  it('create should call service.createRequest with userId from req', async () => {
    const dto: CreateLeaveRequestDto = {
      leaveTypeId: 2,
      startDate: '2025-12-01',
      endDate: '2025-12-03',
      reason: 'personal',
      status: 'pending',
    } as any;
    const req = { user: { id: 42 } } as any;
    serviceMock.createRequest.mockResolvedValue({ id: 1, ...dto, userId: 42 });

    await expect(controller.create(dto, req)).resolves.toEqual({ id: 1, ...dto, userId: 42 });
    expect(serviceMock.createRequest).toHaveBeenCalledWith(dto, 42);
  });

  it('findAll should call service.findAllRequests', async () => {
    serviceMock.findAllRequests.mockResolvedValue([{ id: 1 }]);
    await expect(controller.findAll()).resolves.toEqual([{ id: 1 }]);
    expect(serviceMock.findAllRequests).toHaveBeenCalled();
  });

  it('findOne should call service.findRequestById with numeric id', async () => {
    serviceMock.findRequestById.mockResolvedValue({ id: 3 });
    await expect(controller.findOne('3')).resolves.toEqual({ id: 3 });
    expect(serviceMock.findRequestById).toHaveBeenCalledWith(3);
  });

  it('update should call service.updateRequest with numeric id and dto', async () => {
    const dto: UpdateLeaveRequestDto = { status: 'approved' } as any;
    serviceMock.updateRequest.mockResolvedValue({ id: 7, ...dto });
    await expect(controller.update('7', dto)).resolves.toEqual({ id: 7, ...dto });
    expect(serviceMock.updateRequest).toHaveBeenCalledWith(7, dto);
  });
});
