import { Module } from '@nestjs/common';
import { StockReceiptsService } from './stock-receipts.service';
import { StockReceiptsController } from './stock-receipts.controller';

@Module({
  controllers: [StockReceiptsController],
  providers: [StockReceiptsService],
})
export class StockReceiptsModule {}
