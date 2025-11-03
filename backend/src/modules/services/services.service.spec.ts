import { Test, TestingModule } from '@nestjs/testing';
import { ServicesService } from './services.service';
import { ServicesRepository } from './repository/service.repository'; // <- relative import
import { CreateServiceDto } from './dto/create-service.dto';
import { UpdateServiceDto } from './dto/update-service.dto';

describe('ServicesService', () => {
    let service: ServicesService;
    const repoMock = {
        create: jest.fn(),
        findAll: jest.fn(),
        findOne: jest.fn(),
        update: jest.fn(),
        remove: jest.fn(),
        searchServices: jest.fn(),
    };

    beforeEach(async () => {
        jest.clearAllMocks();
        const module: TestingModule = await Test.createTestingModule({
            providers: [
                ServicesService,
                { provide: ServicesRepository, useValue: repoMock }, // register mock
            ],
        }).compile();

        service = module.get<ServicesService>(ServicesService);
    });

    it('create should call repository.create and return created service', async () => {
        const dto = { name: 's', price: 10, bufferTime: 30 };
        repoMock.create.mockResolvedValue({ id: 1, ...dto });
        await expect(service.create(dto as any)).resolves.toEqual({ id: 1, ...dto });
        expect(repoMock.create).toHaveBeenCalledWith(dto);
    });

    it('findAll should call repository.findAll and return list', async () => {
        const list = [{ id: 1 }, { id: 2 }];
        repoMock.findAll.mockResolvedValue(list);

        await expect(service.findAll()).resolves.toEqual(list);
        expect(repoMock.findAll).toHaveBeenCalled();
    });

    it('findOne should call repository.findOne with id and return item', async () => {
        const item = { id: 5, serviceName: 'Cut' };
        repoMock.findOne.mockResolvedValue(item);

        await expect(service.findOne(5)).resolves.toEqual(item);
        expect(repoMock.findOne).toHaveBeenCalledWith(5);
    });

    it('update should call repository.update with id and dto and return updated', async () => {
        const dto = { price: 120 } as UpdateServiceDto;
        const updated = { id: 3, ...dto };
        repoMock.update.mockResolvedValue(updated);

        await expect(service.update(3, dto)).resolves.toEqual(updated);
        expect(repoMock.update).toHaveBeenCalledWith(3, dto);
    });

    it('remove should call repository.remove with id and return result', async () => {
        const deleted = { id: 4 };
        repoMock.remove.mockResolvedValue(deleted);

        await expect(service.remove(4)).resolves.toEqual(deleted);
        expect(repoMock.remove).toHaveBeenCalledWith(4);
    });

    it('searchServices should call repository.searchServices and return results', async () => {
        const q = 'term';
        const results = [{ id: 1, name: 'Service A' }];

        // service builds filter array and passes to repository
        const expectedFilter = [{ name: { contains: q, mode: 'insensitive' } }];

        repoMock.searchServices.mockResolvedValue(results);

        await expect(service.searchServices(q)).resolves.toEqual(results);
        expect(repoMock.searchServices).toHaveBeenCalledWith(expectedFilter);
    });
});