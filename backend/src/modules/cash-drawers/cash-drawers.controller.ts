import { Controller, Get, Post, Body, Patch, Param, Delete } from '@nestjs/common';
import { CashDrawersService } from './cash-drawers.service';
import { CreateCashDrawerDto } from './dto/create-cash-drawer.dto';
import { UpdateCashDrawerDto } from './dto/update-cash-drawer.dto';

@Controller('cash-drawers')
export class CashDrawersController {
  constructor(private readonly cashDrawersService: CashDrawersService) {}

  @Post()
  create(@Body() createCashDrawerDto: CreateCashDrawerDto) {
    return this.cashDrawersService.create(createCashDrawerDto);
  }

  @Get()
  findAll() {
    return this.cashDrawersService.findAll();
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.cashDrawersService.findOne(+id);
  }

  @Patch(':id')
  update(@Param('id') id: string, @Body() updateCashDrawerDto: UpdateCashDrawerDto) {
    return this.cashDrawersService.update(+id, updateCashDrawerDto);
  }

  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.cashDrawersService.remove(+id);
  }
}
