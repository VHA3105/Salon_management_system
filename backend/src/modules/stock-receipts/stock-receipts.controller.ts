import { Controller, Get, Post, Body, Patch, Param, Delete, ParseIntPipe } from '@nestjs/common';
import { StockReceiptsService } from './stock-receipts.service';
import { CreateStockReceiptDto } from './dto/create-stock-receipt.dto';
import { UpdateStockReceiptDto } from './dto/update-stock-receipt.dto';

@Controller('stock-receipts')
export class StockReceiptsController {
  constructor(private readonly stockReceiptsService: StockReceiptsService) { }

  @Post()
  create(@Body() createStockReceiptDto: CreateStockReceiptDto) {
    return this.stockReceiptsService.createReceipt(createStockReceiptDto);
  }

  @Get()
  findAll() {
    return this.stockReceiptsService.findAllReceipts();
  }

  @Get(':id')
  findOne(@Param('id', ParseIntPipe) id: number) {
    return this.stockReceiptsService.findReceiptByProductId(id);
  }

  @Patch(':id')
  update(@Param('id', ParseIntPipe) id: number, @Body() updateStockReceiptDto: UpdateStockReceiptDto) {
    return this.stockReceiptsService.updateReceipt(id, updateStockReceiptDto);
  }

  @Delete(':id')
  remove(@Param('id', ParseIntPipe) id: number) {
    return this.stockReceiptsService.deleteReceipt(id);
  }

  @Get('filter/:startDate/:endDate')
  filterByDateRange(
    @Param('startDate') startDate: string,
    @Param('endDate') endDate: string,
  ) {
    return this.stockReceiptsService.filterReceiptsByDateRange(
      new Date(startDate),
      new Date(endDate),
    );
  }

  @Get('alerts')
  alertExpiredProducts(
    @Param('days', new ParseIntPipe({ optional: true })) days: number,
  ) {
    return this.stockReceiptsService.AlartExpiredProducts(days || 30);
  }
}
