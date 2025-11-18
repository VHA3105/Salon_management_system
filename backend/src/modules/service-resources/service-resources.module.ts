import { Module } from '@nestjs/common';
import { ServiceResourcesService } from './service-resources.service';
import { ServiceResourcesController } from './service-resources.controller';
import { PrismaService } from 'src/database/prisma.service';
import { PrismaModule } from 'src/database/prisma.module';

@Module({
  imports: [PrismaModule],
  controllers: [ServiceResourcesController],
  providers: [ServiceResourcesService, PrismaService],
})
export class ServiceResourcesModule { }
