import { Controller, Get, Post, Body, Patch, Param, Delete } from '@nestjs/common';
import { UsershiftService } from './usershift.service';
import { CreateUsershiftDto } from './dto/create-usershift.dto';
import { UpdateUsershiftDto } from './dto/update-usershift.dto';

@Controller('usershift')
export class UsershiftController {
  constructor(private readonly usershiftService: UsershiftService) {}

  @Post()
  create(@Body() createUsershiftDto: CreateUsershiftDto) {
    return this.usershiftService.create(createUsershiftDto);
  }

  @Get()
  findAll() {
    return this.usershiftService.findAll();
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.usershiftService.findOne(+id);
  }

  @Patch(':id')
  update(@Param('id') id: string, @Body() updateUsershiftDto: UpdateUsershiftDto) {
    return this.usershiftService.update(+id, updateUsershiftDto);
  }

  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.usershiftService.remove(+id);
  }
}
