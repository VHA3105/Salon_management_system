/* eslint-disable prettier/prettier */
import { Module } from '@nestjs/common';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { RolesModule } from './modules/roles/roles.module';
import { UsersModule } from './modules/users/users.module';
import { CustomersModule } from './modules/customers/customers.module';
import { ResourcesModule } from './modules/resources/resources.module';
import { ServicesModule } from './modules/services/services.module';
import { ServiceResourcesModule } from './modules/service-resources/service-resources.module';
import { TimeLogsModule } from './modules/time-logs/time-logs.module';
import { AppointmentsModule } from './modules/appointments/appointments.module';
import { TreatmentPlansModule } from './modules/treatment-plans/treatment-plans.module';
import { TreatmentLogsModule } from './modules/treatment-logs/treatment-logs.module';
import { BillsModule } from './modules/bills/bills.module';
import { BillDetailsModule } from './modules/bill-details/bill-details.module';
import { PaymentsModule } from './modules/payments/payments.module';
import { ProductsModule } from './modules/products/products.module';
import { StockReceiptsModule } from './modules/stock-receipts/stock-receipts.module';
import { ConsumptionLogsModule } from './modules/consumption-logs/consumption-logs.module';
import { PayrollTotalsModule } from './modules/payroll-totals/payroll-totals.module';
import { CashDrawersModule } from "./modules/cash-drawers/cash-drawers.module";
import { AuthModule } from './modules/auth/auth.module';
import { LeaveRequestModule } from './modules/leave_request/leave_request.module';

@Module({
  imports: [AuthModule, RolesModule, UsersModule, CustomersModule, ResourcesModule, ServicesModule, ServiceResourcesModule, TimeLogsModule, AppointmentsModule, TreatmentPlansModule, TreatmentLogsModule, BillsModule, BillDetailsModule, PaymentsModule, ProductsModule, StockReceiptsModule, ConsumptionLogsModule, PayrollTotalsModule, CashDrawersModule, LeaveRequestModule],
  controllers: [AppController],
  providers: [AppService],
})
export class AppModule { }
