/* eslint-disable prettier/prettier */
import { Test, TestingModule } from '@nestjs/testing';
import { ProductsService } from './products.service';
import { ProductsRepository } from './repository/product.repository';
import { CreateProductDto } from './dto/create-product.dto';
import { UpdateProductDto } from './dto/update-product.dto';

describe('ProductsService', () => {
    let service: ProductsService;
    let repoMock: jest.Mocked<Partial<ProductsRepository>>;

    beforeEach(async () => {
        repoMock = {
            create: jest.fn(),
            findAll: jest.fn(),
            findOne: jest.fn(),
            update: jest.fn(),
            remove: jest.fn(),
            searchProducts: jest.fn(),
        };

        const module: TestingModule = await Test.createTestingModule({
            providers: [
                ProductsService,
                { provide: ProductsRepository, useValue: repoMock },
            ],
        }).compile();

        service = module.get<ProductsService>(ProductsService);
        jest.clearAllMocks();
    });

    it('create should call repository.create and return created product', async () => {
        const dto = { nameProduct: 'Prod A', calculation: 'pcs', minThreshold: 5 } as CreateProductDto;
        const expected = { id: 1, ...dto };
        repoMock.create!.mockResolvedValue(expected);

        await expect(service.create(dto)).resolves.toEqual(expected);
        expect(repoMock.create).toHaveBeenCalledWith(dto);
    });

    it('findAll should call repository.findAll and return list', async () => {
        const list = [{ id: 1 }, { id: 2 }];
        repoMock.findAll!.mockResolvedValue(list);

        await expect(service.findAll()).resolves.toEqual(list);
        expect(repoMock.findAll).toHaveBeenCalled();
    });

    it('findOne should call repository.findOne with id and return item', async () => {
        const item = { id: 5, nameProduct: 'X' };
        repoMock.findOne!.mockResolvedValue(item);

        await expect(service.findOne(5)).resolves.toEqual(item);
        expect(repoMock.findOne).toHaveBeenCalledWith(5);
    });

    it('update should call repository.update with id and dto and return updated', async () => {
        const dto = { minThreshold: 10 } as UpdateProductDto;
        const updated = { id: 3, ...dto };
        repoMock.update!.mockResolvedValue(updated);

        await expect(service.update(3, dto)).resolves.toEqual(updated);
        expect(repoMock.update).toHaveBeenCalledWith(3, dto);
    });

    it('remove should call repository.remove with id and return result', async () => {
        const deleted = { id: 4 };
        repoMock.remove!.mockResolvedValue(deleted);

        await expect(service.remove(4)).resolves.toEqual(deleted);
        expect(repoMock.remove).toHaveBeenCalledWith(4);
    });

    it('searchProducts should call repository.searchProducts and return results', async () => {
        const q = 'term';
        const results = [{ id: 7, nameProduct: 'term' }];
        repoMock.searchProducts!.mockResolvedValue(results);

        await expect(service.searchProducts(q)).resolves.toEqual(results);
        expect(repoMock.searchProducts).toHaveBeenCalledWith(q);
    });
});