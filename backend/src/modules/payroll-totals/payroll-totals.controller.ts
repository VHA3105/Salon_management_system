import { Controller, Get, Post, Body, Patch, Param, Delete } from '@nestjs/common';
import { PayrollTotalsService } from './payroll-totals.service';
import { CreatePayrollTotalDto } from './dto/create-payroll-total.dto';
import { UpdatePayrollTotalDto } from './dto/update-payroll-total.dto';

@Controller('payroll-totals')
export class PayrollTotalsController {
  constructor(private readonly payrollTotalsService: PayrollTotalsService) {}

  @Post()
  create(@Body() createPayrollTotalDto: CreatePayrollTotalDto) {
    return this.payrollTotalsService.create(createPayrollTotalDto);
  }

  @Get()
  findAll() {
    return this.payrollTotalsService.findAll();
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.payrollTotalsService.findOne(+id);
  }

  @Patch(':id')
  update(@Param('id') id: string, @Body() updatePayrollTotalDto: UpdatePayrollTotalDto) {
    return this.payrollTotalsService.update(+id, updatePayrollTotalDto);
  }

  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.payrollTotalsService.remove(+id);
  }
}
