/* eslint-disable prettier/prettier */
import { Test, TestingModule } from '@nestjs/testing';
import { ShiftController } from './shift.controller';
import { ShiftService } from './shift.service';

describe('ShiftController', () => {
  let controller: ShiftController;

  const mockShiftService = {
    create: jest.fn().mockResolvedValue({ id: 1, name: 'mock' }),
    findAll: jest.fn().mockResolvedValue([{ id: 1, name: 'mock' }]),
    findOne: jest.fn().mockResolvedValue({ id: 1, name: 'mock' }),
    update: jest.fn().mockResolvedValue({ id: 1, name: 'updated' }),
    remove: jest.fn().mockResolvedValue({ id: 1 }),
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [ShiftController],
      providers: [{ provide: ShiftService, useValue: mockShiftService }],
    }).compile();

    controller = module.get<ShiftController>(ShiftController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
});
