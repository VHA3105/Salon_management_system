/* eslint-disable prettier/prettier */
import { Injectable } from '@nestjs/common';
import { CreateProductDto } from './dto/create-product.dto';
import { UpdateProductDto } from './dto/update-product.dto';
import { ProductsRepository } from './repository/products.repository';
@Injectable()
export class ProductsService {
  constructor(private readonly productsRepository: ProductsRepository) { }

  create(data: CreateProductDto) {
    return this.productsRepository.create(data);
  }

  findAll() {
    return this.productsRepository.findAll();
  }

  findOne(id: number) {
    return this.productsRepository.findOne(id);
  }

  update(id: number, data: UpdateProductDto) {
    return this.productsRepository.update(id, data);
  }

  remove(id: number) {
    return this.productsRepository.remove(id);
  }

  searchProducts(query: string) {
    return this.productsRepository.searchProducts(query);
  }
}
