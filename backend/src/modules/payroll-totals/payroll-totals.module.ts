import { Module } from '@nestjs/common';
import { PayrollTotalsService } from './payroll-totals.service';
import { PayrollTotalsController } from './payroll-totals.controller';
import { PrismaService } from 'src/database/prisma.service';

@Module({
  controllers: [PayrollTotalsController],
  providers: [PayrollTotalsService, PrismaService],
})
<<<<<<< HEAD
export class PayrollTotalsModule { }
=======
export class PayrollTotalsModule { }
>>>>>>> 634937f203dd915c1e1a9b2e1b36c84242e5c1d5
