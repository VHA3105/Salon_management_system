/* eslint-disable prettier/prettier */
import { Test, TestingModule } from '@nestjs/testing';
import { LeaveRequestService } from './leave_request.service';
import { LeaveRequestRepository } from './repository/leave_request.repository';
import { CreateLeaveRequestDto } from './dto/create-leave_request.dto';
import { UpdateLeaveRequestDto } from './dto/update-leave_request.dto';
describe('LeaveRequestService', () => {
  let service: LeaveRequestService;

  const repoMock = {
    findByUseranDate: jest.fn(),
    createRequest: jest.fn(),
    findAll: jest.fn(),
    findById: jest.fn(),
    updateStatus: jest.fn(),
  };

  beforeEach(async () => {
    jest.clearAllMocks();
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        LeaveRequestService,
        { provide: LeaveRequestRepository, useValue: repoMock },
      ],
    }).compile();

    service = module.get<LeaveRequestService>(LeaveRequestService);
  });

  it('should create request when none exists', async () => {
    const dto: CreateLeaveRequestDto = {
      leaveTypeId: 1,
      startDate: '2025-11-10',
      endDate: '2025-11-12',
      reason: 'vacation',
      status: 'pending',
    } as any;
    repoMock.findByUseranDate.mockResolvedValue(null);
    repoMock.createRequest.mockResolvedValue({ id: 1, ...dto, userId: 7 });

    await expect(service.createRequest(dto, 7)).resolves.toEqual({ id: 1, ...dto, userId: 7 });
    expect(repoMock.findByUseranDate).toHaveBeenCalledWith(7, dto.startDate, dto.endDate);
    expect(repoMock.createRequest).toHaveBeenCalledWith({ ...dto, userId: 7 });
  });

  it('should throw when duplicate leave request exists', async () => {
    const dto: CreateLeaveRequestDto = {
      leaveTypeId: 1,
      startDate: '2025-11-10',
      endDate: '2025-11-12',
      reason: 'vacation',
      status: 'pending',
    } as any;
    repoMock.findByUseranDate.mockResolvedValue({ id: 2 });

    await expect(service.createRequest(dto, 7)).rejects.toThrow('Leave request already exists');
    expect(repoMock.createRequest).not.toHaveBeenCalled();
  });

  it('findAllRequests should return list', async () => {
    const items = [{ id: 1 }];
    repoMock.findAll.mockResolvedValue(items);
    await expect(service.findAllRequests()).resolves.toEqual(items);
    expect(repoMock.findAll).toHaveBeenCalled();
  });

  it('findRequestById should return item', async () => {
    const item = { id: 5 };
    repoMock.findById.mockResolvedValue(item);
    await expect(service.findRequestById(5)).resolves.toEqual(item);
    expect(repoMock.findById).toHaveBeenCalledWith(5);
  });

  it('updateRequest should call repository.updateStatus and return result', async () => {
    const dto: UpdateLeaveRequestDto = { status: 'approved' } as any;
    repoMock.updateStatus.mockResolvedValue({ id: 9, ...dto });
    await expect(service.updateRequest(9, dto)).resolves.toEqual({ id: 9, ...dto });
    expect(repoMock.updateStatus).toHaveBeenCalledWith(9, dto);
  });
});
