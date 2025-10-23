import { Module } from '@nestjs/common';
import { PayrollTotalsService } from './payroll-totals.service';
import { PayrollTotalsController } from './payroll-totals.controller';

@Module({
  controllers: [PayrollTotalsController],
  providers: [PayrollTotalsService],
})
export class PayrollTotalsModule {}
