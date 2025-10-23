import { Module } from '@nestjs/common';
import { CashDrawersService } from './cash-drawers.service';
import { CashDrawersController } from './cash-drawers.controller';

@Module({
  controllers: [CashDrawersController],
  providers: [CashDrawersService],
})
export class CashDrawersModule {}
