import { Module } from '@nestjs/common';
import { ProductsController } from './products.controller';
import { ProductsService } from './products.service';
import { ProductsRepository } from './repository/products.repository';
import { PrismaModule } from '../../database/prisma/prisma.module'; // nếu repository dùng PrismaService

@Module({
  imports: [PrismaModule],
  controllers: [ProductsController],
  providers: [ProductsService, ProductsRepository],
  exports: [ProductsRepository], // optional: export nếu module khác cần
})
export class ProductsModule { }
