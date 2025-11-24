/* eslint-disable prettier/prettier */
import { Controller, Get, Post, Body, Patch, Param, Delete, Query, ParseIntPipe } from '@nestjs/common';
import { PayrollTotalsService } from './payroll-totals.service';
import { CreatePayrollTotalDto } from './dto/create-payroll-total.dto';
import { UpdatePayrollTotalDto } from './dto/update-payroll-total.dto';

@Controller('payroll-totals')
export class PayrollTotalsController {
  constructor(private readonly payrollTotalsService: PayrollTotalsService) { }

  @Post()
  create(@Body() data: CreatePayrollTotalDto) {
    return this.payrollTotalsService.savePayrollTotal(data);
  }

  @Get('report')
  getReport(@Query('month') month: string) {
    return this.payrollTotalsService.getMonthlyReport(month);
  }

  @Get('suggested-bonus')
  getBonus(
    @Query('userId', ParseIntPipe) userId: number,
    @Query('month') month: string,
  ) {
    return this.payrollTotalsService.caculateSumBonus(userId, month);
  }
}
