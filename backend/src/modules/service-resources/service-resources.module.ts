import { Module } from '@nestjs/common';
import { ServiceResourcesService } from './service-resources.service';
import { ServiceResourcesController } from './service-resources.controller';

@Module({
  controllers: [ServiceResourcesController],
  providers: [ServiceResourcesService],
})
export class ServiceResourcesModule {}
