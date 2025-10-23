import { Module } from '@nestjs/common';
import { ConsumptionLogsService } from './consumption-logs.service';
import { ConsumptionLogsController } from './consumption-logs.controller';

@Module({
  controllers: [ConsumptionLogsController],
  providers: [ConsumptionLogsService],
})
export class ConsumptionLogsModule {}
