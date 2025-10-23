/* eslint-disable prettier/prettier */
import { Test, TestingModule } from '@nestjs/testing';
import { CustomersController } from './customers.controller';
import { CustomersService } from './customers.service';
import { CreateCustomerDto } from './dto/create-customer.dto';
import { UpdateCustomerDto } from './dto/update-customer.dto';

describe('CustomersController', () => {
    let controller: CustomersController;
    const mockService = {
        create: jest.fn(),
        findAll: jest.fn(),
        findOne: jest.fn(),
        update: jest.fn(),
        remove: jest.fn(),
        searchCustomers: jest.fn(),
    };

    beforeEach(async () => {
        const module: TestingModule = await Test.createTestingModule({
            controllers: [CustomersController],
            providers: [{ provide: CustomersService, useValue: mockService }],
        }).compile();

        controller = module.get<CustomersController>(CustomersController);
        jest.clearAllMocks();
    });

    it('should call create and return result', async () => {
        const dto: CreateCustomerDto = { nameCustomer: 'A', phone: '0123', address: 'Addr' } as any;
        mockService.create.mockResolvedValue({ id: 1, ...dto });

        await expect(controller.create(dto)).resolves.toEqual({ id: 1, ...dto });
        expect(mockService.create).toHaveBeenCalledWith(dto);
    });

    it('should call findAll and return list', async () => {
        const list = [{ id: 1 }, { id: 2 }];
        mockService.findAll.mockResolvedValue(list);

        await expect(controller.findAll()).resolves.toEqual(list);
        expect(mockService.findAll).toHaveBeenCalled();
    });

    it('should call findOne with numeric id', async () => {
        mockService.findOne.mockResolvedValue({ id: 5 });

        await expect(controller.findOne('5')).resolves.toEqual({ id: 5 });
        expect(mockService.findOne).toHaveBeenCalledWith(5);
    });

    it('should call update with numeric id and dto', async () => {
        const dto: UpdateCustomerDto = { address: 'New' } as any;
        mockService.update.mockResolvedValue({ id: 2, ...dto });

        await expect(controller.update('2', dto)).resolves.toEqual({ id: 2, ...dto });
        expect(mockService.update).toHaveBeenCalledWith(2, dto);
    });

    it('should call remove with numeric id', async () => {
        mockService.remove.mockResolvedValue({ id: 3 });

        await expect(controller.remove('3')).resolves.toEqual({ id: 3 });
        expect(mockService.remove).toHaveBeenCalledWith(3);
    });

    it('should call search and return results', async () => {
        const q = 'john';
        const res = [{ id: 1, nameCustomer: 'john' }];
        mockService.searchCustomers.mockResolvedValue(res);

        await expect(controller.search(q)).resolves.toEqual(res);
        expect(mockService.searchCustomers).toHaveBeenCalledWith(q);
    });
});

