/* eslint-disable prettier/prettier */
import { Controller, Get, Post, Body, ParseIntPipe, Query } from '@nestjs/common';
import { CashDrawersService } from './cash-drawers.service';
import { OpenShiftDto } from './dto/open-cash-drawer.dto';
import { CloseShiftDto } from './dto/close-cash-drawer.dto';

@Controller('cash-drawers')
export class CashDrawersController {
  constructor(private readonly cashDrawersService: CashDrawersService) { }

  @Post('open')
  open(
    @Query('userId', ParseIntPipe) userId: number,
    @Body() dto: OpenShiftDto
  ) {
    return this.cashDrawersService.openShift(userId, dto);
  }

  @Post('close')
  close(
    @Query('userId', ParseIntPipe) userId: number,
    @Body() dto: CloseShiftDto
  ) {
    return this.cashDrawersService.closeShift(userId, dto);
  }


  @Get('current')
  getCurrent(@Query('userId', ParseIntPipe) userId: number) {
    return this.cashDrawersService.getCurrentShift(userId);
  }
}
