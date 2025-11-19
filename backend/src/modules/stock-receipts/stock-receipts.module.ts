import { Module } from '@nestjs/common';
import { StockReceiptsService } from './stock-receipts.service';
import { StockReceiptsController } from './stock-receipts.controller';
import { PrismaService } from 'src/database/prisma.service';
import { PrismaModule } from 'src/database/prisma.module';

@Module({
  imports: [PrismaModule],
  controllers: [StockReceiptsController],
  providers: [StockReceiptsService, PrismaService],
})
export class StockReceiptsModule { }
