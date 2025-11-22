import { Module } from '@nestjs/common';
import { CashDrawersService } from './cash-drawers.service';
import { CashDrawersController } from './cash-drawers.controller';
import { PrismaService } from 'src/database/prisma.service';
import { PrismaModule } from 'src/database/prisma.module';

@Module({
  imports: [PrismaModule],
  controllers: [CashDrawersController],
  providers: [CashDrawersService, PrismaService],
})
export class CashDrawersModule { }
