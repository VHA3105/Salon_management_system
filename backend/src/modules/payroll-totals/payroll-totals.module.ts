import { Module } from '@nestjs/common';
import { PayrollTotalsService } from './payroll-totals.service';
import { PayrollTotalsController } from './payroll-totals.controller';
import { PrismaService } from 'src/database/prisma.service';

@Module({
  controllers: [PayrollTotalsController],
  providers: [PayrollTotalsService, PrismaService],
})
  export class PayrollTotalsModule { }