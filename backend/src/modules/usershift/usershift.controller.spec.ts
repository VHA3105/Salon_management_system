import { Test, TestingModule } from '@nestjs/testing';
import { UsershiftController } from './usershift.controller';
import { UsershiftService } from './usershift.service';
import { CreateUsershiftDto } from './dto/create-usershift.dto';
import { UpdateUsershiftDto } from './dto/update-usershift.dto';

describe('UsershiftController', () => {
  let controller: UsershiftController;
  const mockService = {
    create: jest.fn(),
    findAll: jest.fn(),
    findUserId: jest.fn(),
    findShiftId: jest.fn(),
    updateUserId: jest.fn(),
    updateShiftId: jest.fn(),
    removeUserId: jest.fn(),
    removeShiftId: jest.fn(),
  };

  beforeEach(async () => {
    jest.clearAllMocks();
    const module: TestingModule = await Test.createTestingModule({
      controllers: [UsershiftController],
      providers: [{ provide: UsershiftService, useValue: mockService }],
    }).compile();

    controller = module.get<UsershiftController>(UsershiftController);
  });

  it('create should call service.create and return result', async () => {
    const dto: CreateUsershiftDto = { userId: 1, shiftId: 2, dayApply: '2025-11-03' };
    mockService.create.mockResolvedValue({ id: 1, ...dto });
    const res = await controller.create(dto);
    expect(mockService.create).toHaveBeenCalledWith(dto);
    expect(res).toEqual({ id: 1, ...dto });
  });

  it('findAll should call service.findAll', async () => {
    mockService.findAll.mockResolvedValue([]);
    const res = await controller.findAll();
    expect(mockService.findAll).toHaveBeenCalled();
    expect(res).toEqual([]);
  });

  it('find (by userId) should call service.findUserId', async () => {
    mockService.findUserId.mockResolvedValue([{ userId: 1 }]);
    const res = await controller.find('1');
    expect(mockService.findUserId).toHaveBeenCalledWith(1);
    expect(res).toEqual([{ userId: 1 }]);
  });

  it('findByShift should call service.findShiftId', async () => {
    mockService.findShiftId.mockResolvedValue([{ shiftId: 2 }]);
    const res = await controller.findByShift('2');
    expect(mockService.findShiftId).toHaveBeenCalledWith(2);
    expect(res).toEqual([{ shiftId: 2 }]);
  });

  it('update should call service.updateUserId', async () => {
    const dto: UpdateUsershiftDto = { shiftId: 9 };
    mockService.updateUserId.mockResolvedValue({ count: 1 });
    const res = await controller.update('1', dto);
    expect(mockService.updateUserId).toHaveBeenCalledWith(1, dto);
    expect(res).toEqual({ count: 1 });
  });

  it('updateByShift should call service.updateShiftId', async () => {
    const dto: UpdateUsershiftDto = { userId: 4 };
    mockService.updateShiftId.mockResolvedValue({ count: 2 });
    const res = await controller.updateByShift('2', dto);
    expect(mockService.updateShiftId).toHaveBeenCalledWith(2, dto);
    expect(res).toEqual({ count: 2 });
  });

  it('removeUserId should call service.removeUserId', async () => {
    mockService.removeUserId.mockResolvedValue({ count: 1 });
    const res = await controller.removeUserId('1');
    expect(mockService.removeUserId).toHaveBeenCalledWith(1);
    expect(res).toEqual({ count: 1 });
  });

  it('removeByShift should call service.removeShiftId', async () => {
    mockService.removeShiftId.mockResolvedValue({ count: 2 });
    const res = await controller.removeByShift('2');
    expect(mockService.removeShiftId).toHaveBeenCalledWith(2);
    expect(res).toEqual({ count: 2 });
  });
});
