import { Injectable } from '@nestjs/common';
import { CreateBillDetailDto } from '../bills/dto/create-bill-detail.dto';
import { UpdateBillDetailDto } from './dto/update-bill-detail.dto';

@Injectable()
export class BillDetailsService {
  create(createBillDetailDto: CreateBillDetailDto) {
    return 'This action adds a new billDetail';
  }

  findAll() {
    return `This action returns all billDetails`;
  }

  findOne(id: number) {
    return `This action returns a #${id} billDetail`;
  }

  update(id: number, updateBillDetailDto: UpdateBillDetailDto) {
    return `This action updates a #${id} billDetail`;
  }

  remove(id: number) {
    return `This action removes a #${id} billDetail`;
  }
}
