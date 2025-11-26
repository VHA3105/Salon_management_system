import { Test, TestingModule } from '@nestjs/testing';
import { ResourcesService } from './resources.service';
import { PrismaService } from '../../database/prisma.service';
import { CreateResourceDto } from './dto/create-resource.dto';
import { UpdateResourceDto } from './dto/update-resource.dto';

describe('ResourcesService', () => {
  let service: ResourcesService;
  const prismaMock = {
    resource: {
      create: jest.fn(),
      findMany: jest.fn(),
      findUnique: jest.fn(),
      update: jest.fn(),
      delete: jest.fn(),
    },
  };

  beforeEach(async () => {
    jest.clearAllMocks();
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        ResourcesService,
        { provide: PrismaService, useValue: prismaMock },
      ],
    }).compile();

    service = module.get<ResourcesService>(ResourcesService);
  });

  describe('create', () => {
    it('should call prisma.create and return created resource', async () => {
      const dto: CreateResourceDto = { name: 'Brush', quantity: 5 } as any;
      prismaMock.resource.create.mockResolvedValue({ id: 1, ...dto });

      await expect(service.create(dto)).resolves.toEqual({ id: 1, ...dto });
      expect(prismaMock.resource.create).toHaveBeenCalledWith({ data: dto });
    });

    it('should propagate errors from prisma.create', async () => {
      prismaMock.resource.create.mockRejectedValue(new Error('db-fail'));
      await expect(service.create({} as any)).rejects.toThrow('db-fail');
    });
  });

  describe('findAll', () => {
    it('should return list of resources', async () => {
      const list = [{ id: 1, name: 'A' }, { id: 2, name: 'B' }];
      prismaMock.resource.findMany.mockResolvedValue(list);

      await expect(service.findAll()).resolves.toEqual(list);
      expect(prismaMock.resource.findMany).toHaveBeenCalled();
    });

    it('should return empty array when none', async () => {
      prismaMock.resource.findMany.mockResolvedValue([]);
      await expect(service.findAll()).resolves.toEqual([]);
    });
  });

  describe('findOne', () => {
    it('should return resource when found', async () => {
      const item = { id: 3, name: 'X' };
      prismaMock.resource.findUnique.mockResolvedValue(item);

      await expect(service.findOne(3)).resolves.toEqual(item);
      expect(prismaMock.resource.findUnique).toHaveBeenCalledWith({ where: { id: 3 } });
    });

    it('should return null when not found', async () => {
      prismaMock.resource.findUnique.mockResolvedValue(null);
      await expect(service.findOne(99)).resolves.toBeNull();
    });
  });

  describe('update', () => {
    it('should call prisma.update and return updated resource', async () => {
      const dto: UpdateResourceDto = { name: 'NewName' } as any;
      prismaMock.resource.update.mockResolvedValue({ id: 5, ...dto });

      await expect(service.update(5, dto)).resolves.toEqual({ id: 5, ...dto });
      expect(prismaMock.resource.update).toHaveBeenCalledWith({
        where: { id: 5 },
        data: dto,
      });
    });

    it('should propagate errors from prisma.update (e.g., not found)', async () => {
      prismaMock.resource.update.mockRejectedValue(new Error('update-failed'));
      await expect(service.update(123, {} as any)).rejects.toThrow('update-failed');
    });
  });

  describe('remove', () => {
    it('should call prisma.delete and return deleted resource', async () => {
      prismaMock.resource.delete.mockResolvedValue({ id: 7, name: 'Del' });

      await expect(service.remove(7)).resolves.toEqual({ id: 7, name: 'Del' });
      expect(prismaMock.resource.delete).toHaveBeenCalledWith({ where: { id: 7 } });
    });

    it('should propagate errors from prisma.delete (e.g., not found)', async () => {
      prismaMock.resource.delete.mockRejectedValue(new Error('delete-failed'));
      await expect(service.remove(999)).rejects.toThrow('delete-failed');
    });
  });
});