/* eslint-disable prettier/prettier */
import { Test, TestingModule } from '@nestjs/testing';
import { ShiftService } from './shift.service';
import { ShiftRepository } from './repository/shift.repository';

describe('ShiftService', () => {
  let service: ShiftService;
  const repoMock = {
    create: jest.fn().mockResolvedValue({ id: 1, name: 'test' }),
    findAll: jest.fn().mockResolvedValue([{ id: 1, name: 'test' }]),
    findOne: jest.fn().mockResolvedValue({ id: 1, name: 'test' }),
    update: jest.fn().mockResolvedValue({ id: 1, name: 'updated' }),
    remove: jest.fn().mockResolvedValue({ id: 1 }),
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        ShiftService,
        { provide: ShiftRepository, useValue: repoMock }, // <- provide mock
      ],
    }).compile();

    service = module.get<ShiftService>(ShiftService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });

  it('should create a shift', async () => {
    const result = await service.create({ name: 'test' } as any);
    expect(result).toBeDefined();
    expect(repoMock.create).toHaveBeenCalledWith({ name: 'test' });
  });

  it('should find all shifts', async () => {
    const result = await service.findAll();
    expect(result).toBeDefined();
    expect(repoMock.findAll).toHaveBeenCalled();
  });

  it('should find a shift', async () => {
    const result = await service.findOne(1);
    expect(result).toBeDefined();
    expect(repoMock.findOne).toHaveBeenCalledWith(1);
  });

  it('should update a shift', async () => {
    const result = await service.update(1, { name: 'test' } as any);
    expect(result).toBeDefined();
    expect(repoMock.update).toHaveBeenCalledWith(1, { name: 'test' });
  });

  it('should remove a shift', async () => {
    const result = await service.remove(1);
    expect(result).toBeDefined();
    expect(repoMock.remove).toHaveBeenCalledWith(1);
  });
});
