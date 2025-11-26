import { Test, TestingModule } from '@nestjs/testing';
import { UsersService } from './users.service';
import { PrismaService } from '../../database/prisma.service';
import { CreateUserDto } from './dto/create-user.dto';
import { UpdateUserDto } from './dto/update-user.dto';

describe('UsersService', () => {
  let service: UsersService;

  const prismaMock = {
    user: {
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
        UsersService,
        { provide: PrismaService, useValue: prismaMock },
      ],
    }).compile();

    service = module.get<UsersService>(UsersService);
  });

  describe('create', () => {
    it('creates a user and returns it', async () => {
      const dto: CreateUserDto = { name: 'Alice', email: 'a@example.com' } as any;
      prismaMock.user.create.mockResolvedValue({ id: 1, ...dto });

      await expect(service.create(dto)).resolves.toEqual({ id: 1, ...dto });
      expect(prismaMock.user.create).toHaveBeenCalledWith({ data: dto });
    });

    it('propagates errors from prisma.create', async () => {
      prismaMock.user.create.mockRejectedValue(new Error('create-err'));
      await expect(service.create({} as any)).rejects.toThrow('create-err');
    });
  });

  describe('findAll', () => {
    it('returns list of users', async () => {
      const list = [{ id: 1 }, { id: 2 }];
      prismaMock.user.findMany.mockResolvedValue(list);
      await expect(service.findAll()).resolves.toEqual(list);
      expect(prismaMock.user.findMany).toHaveBeenCalled();
    });

    it('returns empty array when none', async () => {
      prismaMock.user.findMany.mockResolvedValue([]);
      await expect(service.findAll()).resolves.toEqual([]);
    });
  });

  describe('findOne', () => {
    it('returns user when found', async () => {
      prismaMock.user.findUnique.mockResolvedValue({ id: 3, name: 'B' });
      await expect(service.findOne(3)).resolves.toEqual({ id: 3, name: 'B' });
      expect(prismaMock.user.findUnique).toHaveBeenCalledWith({ where: { id: 3 } });
    });

    it('returns null when not found', async () => {
      prismaMock.user.findUnique.mockResolvedValue(null);
      await expect(service.findOne(99)).resolves.toBeNull();
    });
  });

  describe('update', () => {
    it('updates and returns user when exists', async () => {
      const dto: UpdateUserDto = { name: 'Updated' } as any;
      prismaMock.user.update.mockResolvedValue({ id: 5, ...dto });

      await expect(service.update(5, dto)).resolves.toEqual({ id: 5, ...dto });
      expect(prismaMock.user.update).toHaveBeenCalledWith({ where: { id: 5 }, data: dto });
    });

    it('propagates errors from prisma.update', async () => {
      prismaMock.user.update.mockRejectedValue(new Error('update-err'));
      await expect(service.update(123, {} as any)).rejects.toThrow('update-err');
    });
  });

  describe('remove', () => {
    it('deletes user and returns deleted record', async () => {
      prismaMock.user.delete.mockResolvedValue({ id: 7 });
      await expect(service.remove(7)).resolves.toEqual({ id: 7 });
      expect(prismaMock.user.delete).toHaveBeenCalledWith({ where: { id: 7 } });
    });

    it('propagates errors from prisma.delete', async () => {
      prismaMock.user.delete.mockRejectedValue(new Error('delete-err'));
      await expect(service.remove(999)).rejects.toThrow('delete-err');
    });
  });
});