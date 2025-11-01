import { Module } from '@nestjs/common';
import { UsershiftService } from './usershift.service';
import { UsershiftController } from './usershift.controller';

@Module({
  controllers: [UsershiftController],
  providers: [UsershiftService],
})
export class UsershiftModule {}
