import { Injectable } from '@nestjs/common';
import { CreatePayrollTotalDto } from './dto/create-payroll-total.dto';
import { UpdatePayrollTotalDto } from './dto/update-payroll-total.dto';

@Injectable()
export class PayrollTotalsService {
  create(createPayrollTotalDto: CreatePayrollTotalDto) {
    return 'This action adds a new payrollTotal';
  }

  findAll() {
    return `This action returns all payrollTotals`;
  }

  findOne(id: number) {
    return `This action returns a #${id} payrollTotal`;
  }

  update(id: number, updatePayrollTotalDto: UpdatePayrollTotalDto) {
    return `This action updates a #${id} payrollTotal`;
  }

  remove(id: number) {
    return `This action removes a #${id} payrollTotal`;
  }
}
