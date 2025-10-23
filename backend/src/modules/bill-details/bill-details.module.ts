import { Module } from '@nestjs/common';
import { BillDetailsService } from './bill-details.service';
import { BillDetailsController } from './bill-details.controller';

@Module({
  controllers: [BillDetailsController],
  providers: [BillDetailsService],
})
export class BillDetailsModule {}
