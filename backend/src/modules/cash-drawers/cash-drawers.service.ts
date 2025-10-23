import { Injectable } from '@nestjs/common';
import { CreateCashDrawerDto } from './dto/create-cash-drawer.dto';
import { UpdateCashDrawerDto } from './dto/update-cash-drawer.dto';

@Injectable()
export class CashDrawersService {
  create(createCashDrawerDto: CreateCashDrawerDto) {
    return 'This action adds a new cashDrawer';
  }

  findAll() {
    return `This action returns all cashDrawers`;
  }

  findOne(id: number) {
    return `This action returns a #${id} cashDrawer`;
  }

  update(id: number, updateCashDrawerDto: UpdateCashDrawerDto) {
    return `This action updates a #${id} cashDrawer`;
  }

  remove(id: number) {
    return `This action removes a #${id} cashDrawer`;
  }
}
