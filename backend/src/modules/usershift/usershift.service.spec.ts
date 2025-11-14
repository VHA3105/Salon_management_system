import { Test, TestingModule } from '@nestjs/testing';
import { UsershiftService } from './usershift.service';
import { UserShiftRepository } from './repository/usershift.repository';
import { BadRequestException, NotFoundException } from '@nestjs/common';

describe('UsershiftService', () => {
  let service: UsershiftService;
  const mockRepo = {
    findUserByDate: jest.fn(),
    create: jest.fn(),
    findAll: jest.fn(),
    findUserId: jest.fn(),
    findShiftId: jest.fn(),
    updateUserId: jest.fn(),
    updateShiftId: jest.fn(),
    removeUserId: jest.fn(),
    removeByShiftId: jest.fn(),
  };

  beforeEach(async () => {
    jest.clearAllMocks();
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        UsershiftService,
        { provide: UserShiftRepository, useValue: mockRepo },
      ],
    }).compile();

    service = module.get<UsershiftService>(UsershiftService);
  });

  it('should create a usershift when valid and not existed', async () => {
    const dto = { userId: 1, shiftId: 2, dayApply: '2025-11-03' };
    mockRepo.findUserByDate.mockResolvedValue(null);
    mockRepo.create.mockResolvedValue({ id: 1, ...dto, dayApply: new Date(dto.dayApply) });

    const res = await service.create(dto as any);
    expect(mockRepo.findUserByDate).toHaveBeenCalledWith(1, new Date(dto.dayApply));
    expect(mockRepo.create).toHaveBeenCalled();
    expect(res).toHaveProperty('id', 1);
  });

  it('should throw BadRequestException when dayApply missing', async () => {
    await expect(service.create({ userId: 1, shiftId: 2 } as any)).rejects.toBeInstanceOf(BadRequestException);
  });

  it('should throw BadRequestException when dayApply invalid date', async () => {
    await expect(service.create({ userId: 1, shiftId: 2, dayApply: 'not-a-date' } as any)).rejects.toBeInstanceOf(BadRequestException);
  });

  it('should throw error when usershift already exists', async () => {
    const dto = { userId: 1, shiftId: 2, dayApply: '2025-11-03' };
    mockRepo.findUserByDate.mockResolvedValue({ userId: 1 });
    await expect(service.create(dto as any)).rejects.toThrow();
    expect(mockRepo.create).not.toHaveBeenCalled();
  });

  it('findUserId should return list when id provided', async () => {
    mockRepo.findUserId.mockResolvedValue([{ userId: 1 }]);
    const res = await service.findUserId(1);
    expect(res).toEqual([{ userId: 1 }]);
  });

  it('findUserId should throw NotFoundException when id falsy', () => {
    expect(() => service.findUserId(0)).toThrow(NotFoundException);
  });

  it('findShiftId should return list when id provided', async () => {
    mockRepo.findShiftId.mockResolvedValue([{ shiftId: 2 }]);
    const res = await service.findShiftId(2);
    expect(res).toEqual([{ shiftId: 2 }]);
  });

  it('findShiftId should throw NotFoundException when id falsy', () => {
    expect(() => service.findShiftId(0)).toThrow(NotFoundException);
  });

  it('updateUserId should call repository', async () => {
    mockRepo.updateUserId.mockResolvedValue({ count: 1 });
    const res = await service.updateUserId(1, { shiftId: 2 } as any);
    expect(mockRepo.updateUserId).toHaveBeenCalledWith(1, { shiftId: 2 });
    expect(res).toEqual({ count: 1 });
  });

  it('removeUserId should call repository', async () => {
    mockRepo.removeUserId.mockResolvedValue({ count: 2 });
    const res = await service.removeUserId(1);
    expect(mockRepo.removeUserId).toHaveBeenCalledWith(1);
    expect(res).toEqual({ count: 2 });
  });

  it('removeShiftId should call repository', async () => {
    mockRepo.removeByShiftId.mockResolvedValue({ count: 3 });
    const res = await service.removeShiftId(5);
    expect(mockRepo.removeByShiftId).toHaveBeenCalledWith(5);
    expect(res).toEqual({ count: 3 });
  });
});
