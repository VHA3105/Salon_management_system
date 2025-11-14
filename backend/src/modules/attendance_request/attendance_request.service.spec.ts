import { Test, TestingModule } from '@nestjs/testing';
import { AttendanceRequestService } from './attendance_request.service';
import { AttendanceRequestRepository } from './repository/attendance_request.repository';
import { CreateAttendanceRequestDto } from './dto/create-attendance_request.dto';
import { NotFoundException, BadRequestException } from '@nestjs/common';

describe('AttendanceRequestService', () => {
  let service: AttendanceRequestService;
  const repoMock = {
    createRequest: jest.fn(),
    getMyRequests: jest.fn(),
    getAllRequests: jest.fn(),
    approveRequest: jest.fn(),
    rejectRequest: jest.fn(),
    deleteRequest: jest.fn(),
    findById: jest.fn(),
  };

  beforeEach(async () => {
    jest.clearAllMocks();
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        AttendanceRequestService,
        { provide: AttendanceRequestRepository, useValue: repoMock },
      ],
    }).compile();

    service = module.get<AttendanceRequestService>(AttendanceRequestService);
  });

  it('createRequest should call repository.createRequest and return result', async () => {
    const dto: CreateAttendanceRequestDto = {
      userId: 1,
      typeRequest: 'correction',
    } as any;
    repoMock.createRequest.mockResolvedValue({ id: 1, ...dto });

    await expect(service.createRequest(dto, dto.userId)).resolves.toEqual({ id: 1, ...dto });
    expect(repoMock.createRequest).toHaveBeenCalledWith(dto, dto.userId);
  });

  it('getMyRequests should call repository.getMyRequests', async () => {
    const results = [{ id: 10, userId: 2 }];
    repoMock.getMyRequests.mockResolvedValue(results);

    await expect(service.getMyRequests(2)).resolves.toEqual(results);
    expect(repoMock.getMyRequests).toHaveBeenCalledWith(2);
  });

  it('getAllRequests should call repository.getAllRequests', async () => {
    const results = [{ id: 1 }];
    repoMock.getAllRequests.mockResolvedValue(results);

    await expect(service.getAllRequests()).resolves.toEqual(results);
    expect(repoMock.getAllRequests).toHaveBeenCalled();
  });

  describe('approve', () => {
    it('should approve when request exists and is Pending', async () => {
      repoMock.findById.mockResolvedValue({ id: 5, status: 'Pending' });
      repoMock.approveRequest.mockResolvedValue({ id: 5, status: 'Approved' });

      await expect(service.approve(5, 99)).resolves.toEqual({ id: 5, status: 'Approved' });
      expect(repoMock.findById).toHaveBeenCalledWith(5);
      expect(repoMock.approveRequest).toHaveBeenCalledWith(5, 99);
    });

    it('should throw NotFoundException when request not found', async () => {
      repoMock.findById.mockResolvedValue(null);
      await expect(service.approve(10, 1)).rejects.toBeInstanceOf(NotFoundException);
      expect(repoMock.approveRequest).not.toHaveBeenCalled();
    });

    it('should throw BadRequestException when request already processed', async () => {
      repoMock.findById.mockResolvedValue({ id: 6, status: 'Approved' });
      await expect(service.approve(6, 1)).rejects.toBeInstanceOf(BadRequestException);
      expect(repoMock.approveRequest).not.toHaveBeenCalled();
    });
  });

  describe('reject', () => {
    it('should reject when request exists and is Pending', async () => {
      repoMock.findById.mockResolvedValue({ id: 6, status: 'Pending' });
      repoMock.rejectRequest.mockResolvedValue({ id: 6, status: 'Rejected' });

      await expect(service.reject(6, 100)).resolves.toEqual({ id: 6, status: 'Rejected' });
      expect(repoMock.findById).toHaveBeenCalledWith(6);
      expect(repoMock.rejectRequest).toHaveBeenCalledWith(6, 100);
    });

    it('should throw NotFoundException when request not found', async () => {
      repoMock.findById.mockResolvedValue(null);
      await expect(service.reject(11, 1)).rejects.toBeInstanceOf(NotFoundException);
      expect(repoMock.rejectRequest).not.toHaveBeenCalled();
    });

    it('should throw BadRequestException when request already processed', async () => {
      repoMock.findById.mockResolvedValue({ id: 7, status: 'Rejected' });
      await expect(service.reject(7, 1)).rejects.toBeInstanceOf(BadRequestException);
      expect(repoMock.rejectRequest).not.toHaveBeenCalled();
    });
  });

  describe('remove', () => {
    it('should remove when request exists and is Pending', async () => {
      repoMock.findById.mockResolvedValue({ id: 7, status: 'Pending' });
      repoMock.deleteRequest.mockResolvedValue({ id: 7 });

      await expect(service.remove(7)).resolves.toEqual({ id: 7 });
      expect(repoMock.findById).toHaveBeenCalledWith(7);
      expect(repoMock.deleteRequest).toHaveBeenCalledWith(7);
    });

    it('should throw NotFoundException when request not found', async () => {
      repoMock.findById.mockResolvedValue(null);
      await expect(service.remove(12)).rejects.toBeInstanceOf(NotFoundException);
      expect(repoMock.deleteRequest).not.toHaveBeenCalled();
    });

    it('should throw BadRequestException when request already processed', async () => {
      repoMock.findById.mockResolvedValue({ id: 8, status: 'Approved' });
      await expect(service.remove(8)).rejects.toBeInstanceOf(BadRequestException);
      expect(repoMock.deleteRequest).not.toHaveBeenCalled();
    });
  });
});
