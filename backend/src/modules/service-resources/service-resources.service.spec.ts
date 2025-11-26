import { Test, TestingModule } from '@nestjs/testing';
import { ServiceResourcesService } from './service-resources.service';
import { PrismaService } from '../../database/prisma.service';

describe('ServiceResourcesService', () => {
  let service: ServiceResourcesService;

  const prismaMock = {
    serviceResource: {
      create: jest.fn(),
      findMany: jest.fn(),
      delete: jest.fn(),
    },
  };

  beforeEach(async () => {
    jest.clearAllMocks();
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        ServiceResourcesService,
        { provide: PrismaService, useValue: prismaMock },
      ],
    }).compile();

    service = module.get<ServiceResourcesService>(ServiceResourcesService);
  });

  describe('create', () => {
    it('creates a service-resource relation', async () => {
      const dto = { serviceId: 1, resourceId: 2 };
      prismaMock.serviceResource.create.mockResolvedValue({ id: 10, ...dto });

      await expect(service.create(dto as any)).resolves.toEqual({ id: 10, ...dto });
      expect(prismaMock.serviceResource.create).toHaveBeenCalledWith({
        data: { serviceId: dto.serviceId, resourceId: dto.resourceId },
      });
    });

    it('propagates prisma errors on create', async () => {
      prismaMock.serviceResource.create.mockRejectedValue(new Error('create-fail'));
      await expect(service.create({ serviceId: 1, resourceId: 2 } as any)).rejects.toThrow('create-fail');
    });
  });

  describe('findAllService', () => {
    it('returns items for a given service with resource included', async () => {
      const items = [{ id: 1, resource: { id: 2, name: 'R' } }];
      prismaMock.serviceResource.findMany.mockResolvedValue(items);

      await expect(service.findAllService(5)).resolves.toEqual(items);
      expect(prismaMock.serviceResource.findMany).toHaveBeenCalledWith({
        where: { serviceId: 5 },
        include: { resource: true },
      });
    });

    it('propagates errors from prisma.findMany', async () => {
      prismaMock.serviceResource.findMany.mockRejectedValue(new Error('find-fail'));
      await expect(service.findAllService(1)).rejects.toThrow('find-fail');
    });
  });

  describe('findAllResources', () => {
    it('returns items for a given resource with service included', async () => {
      const items = [{ id: 2, service: { id: 3, name: 'S' } }];
      prismaMock.serviceResource.findMany.mockResolvedValue(items);

      await expect(service.findAllResources(9)).resolves.toEqual(items);
      expect(prismaMock.serviceResource.findMany).toHaveBeenCalledWith({
        where: { resourceId: 9 },
        include: { service: true },
      });
    });

    it('propagates errors from prisma.findMany', async () => {
      prismaMock.serviceResource.findMany.mockRejectedValue(new Error('find-fail'));
      await expect(service.findAllResources(1)).rejects.toThrow('find-fail');
    });
  });

  describe('remove', () => {
    it('deletes the relation using composite key', async () => {
      prismaMock.serviceResource.delete.mockResolvedValue({ serviceId: 1, resourceId: 2 });
      await expect(service.remove(1, 2)).resolves.toEqual({ serviceId: 1, resourceId: 2 });
      expect(prismaMock.serviceResource.delete).toHaveBeenCalledWith({
        where: { serviceId_resourceId: { serviceId: 1, resourceId: 2 } },
      });
    });

    it('propagates errors from prisma.delete', async () => {
      prismaMock.serviceResource.delete.mockRejectedValue(new Error('delete-fail'));
      await expect(service.remove(1, 2)).rejects.toThrow('delete-fail');
    });
  });
});