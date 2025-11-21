/* eslint-disable prettier/prettier */
import { Controller, Get, Post, Body, Query, ParseIntPipe } from '@nestjs/common';
import { PaymentsService } from './payments.service';
import { CreatePaymentDto } from './dto/create-payment.dto';

@Controller('payments')
export class PaymentsController {
  constructor(private readonly paymentsService: PaymentsService) { }

  @Post()
  create(@Body() createPaymentDto: CreatePaymentDto) {
    return this.paymentsService.create(createPaymentDto);
  }

  @Get()
  findAll(@Query('billId', new ParseIntPipe({ optional: true })) billId?: number) {
    if (billId) {
      return this.paymentsService.findAllByBill(billId);
    }
    return this.paymentsService.findAll();
  }
}
