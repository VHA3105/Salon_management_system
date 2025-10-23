import { Controller, Get, Post, Body, Patch, Param, Delete } from '@nestjs/common';
import { StockReceiptsService } from './stock-receipts.service';
import { CreateStockReceiptDto } from './dto/create-stock-receipt.dto';
import { UpdateStockReceiptDto } from './dto/update-stock-receipt.dto';

@Controller('stock-receipts')
export class StockReceiptsController {
  constructor(private readonly stockReceiptsService: StockReceiptsService) {}

  @Post()
  create(@Body() createStockReceiptDto: CreateStockReceiptDto) {
    return this.stockReceiptsService.create(createStockReceiptDto);
  }

  @Get()
  findAll() {
    return this.stockReceiptsService.findAll();
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.stockReceiptsService.findOne(+id);
  }

  @Patch(':id')
  update(@Param('id') id: string, @Body() updateStockReceiptDto: UpdateStockReceiptDto) {
    return this.stockReceiptsService.update(+id, updateStockReceiptDto);
  }

  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.stockReceiptsService.remove(+id);
  }
}
