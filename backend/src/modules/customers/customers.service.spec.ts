/* eslint-disable prettier/prettier */
import { Test, TestingModule } from '@nestjs/testing';
import { CustomersService } from './customers.service';
import { CustomerRepository } from './repository/customer.repository';
import { CreateCustomerDto } from './dto/create-customer.dto';
import { UpdateCustomerDto } from './dto/update-customer.dto';

describe('CustomersService', () => {
    let service: CustomersService;
    let repoMock: jest.Mocked<Partial<CustomerRepository>>;

    beforeEach(async () => {
        repoMock = {
            create: jest.fn(),
            findAll: jest.fn(),
            findOne: jest.fn(),
            update: jest.fn(),
            remove: jest.fn(),
            searchCustomers: jest.fn(),
        };

        const module: TestingModule = await Test.createTestingModule({
            providers: [
                CustomersService,
                { provide: CustomerRepository, useValue: repoMock },
            ],
        }).compile();

        service = module.get<CustomersService>(CustomersService);
        jest.clearAllMocks();
    });

    it('create should call repository.create and return created customer', async () => {
        const dto = { nameCustomer: 'Alice', phone: '0123' } as CreateCustomerDto;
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
        const item = { id: 5, nameCustomer: 'Bob' };
        repoMock.findOne!.mockResolvedValue(item);

        await expect(service.findOne(5)).resolves.toEqual(item);
        expect(repoMock.findOne).toHaveBeenCalledWith(5);
    });

    it('update should call repository.update with id and dto and return updated', async () => {
        const dto = { address: 'New' } as UpdateCustomerDto;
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

    it('searchCustomers should call repository.searchCustomers and return results', async () => {
        const q = 'john';
        const expectedFilter = {
            OR: [
                { nameCustomer: { contains: q, mode: 'insensitive' } },
                { phone: { contains: q, mode: 'insensitive' } },
                { address: { contains: q, mode: 'insensitive' } },
            ],
        };
        const results = [{ id: 1, nameCustomer: 'John' }];
        repoMock.searchCustomers.mockResolvedValue(results);

        await expect(service.searchCustomers(q)).resolves.toEqual(results);
        expect(repoMock.searchCustomers).toHaveBeenCalledWith(expectedFilter);
    });
});