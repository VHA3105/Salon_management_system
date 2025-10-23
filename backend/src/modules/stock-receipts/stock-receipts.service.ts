import { Injectable } from '@nestjs/common';
import { CreateStockReceiptDto } from './dto/create-stock-receipt.dto';
import { UpdateStockReceiptDto } from './dto/update-stock-receipt.dto';

@Injectable()
export class StockReceiptsService {
  create(createStockReceiptDto: CreateStockReceiptDto) {
    return 'This action adds a new stockReceipt';
  }

  findAll() {
    return `This action returns all stockReceipts`;
  }

  findOne(id: number) {
    return `This action returns a #${id} stockReceipt`;
  }

  update(id: number, updateStockReceiptDto: UpdateStockReceiptDto) {
    return `This action updates a #${id} stockReceipt`;
  }

  remove(id: number) {
    return `This action removes a #${id} stockReceipt`;
  }
}
