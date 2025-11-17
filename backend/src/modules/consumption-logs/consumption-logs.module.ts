import { Module } from '@nestjs/common';
import { ConsumptionLogsService } from './consumption-logs.service';
import { ConsumptionLogsController } from './consumption-logs.controller';
import { PrismaService } from 'src/database/prisma.service';
import { PrismaModule } from 'src/database/prisma.module';

@Module({
  imports: [PrismaModule],
  controllers: [ConsumptionLogsController],
  providers: [ConsumptionLogsService, PrismaService],
})
export class ConsumptionLogsModule { }
