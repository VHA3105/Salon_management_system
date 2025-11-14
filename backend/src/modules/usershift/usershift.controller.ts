/* eslint-disable prettier/prettier */
import { Controller, Get, Post, Body, Patch, Param, Delete } from '@nestjs/common';
import { UsershiftService } from './usershift.service';
import { CreateUsershiftDto } from './dto/create-usershift.dto';
import { UpdateUsershiftDto } from './dto/update-usershift.dto';

@Controller('usershift')
export class UsershiftController {
  constructor(private readonly usershiftService: UsershiftService) { }

  @Post()
  create(@Body() createUsershiftDto: CreateUsershiftDto) {
    return this.usershiftService.create(createUsershiftDto);
  }

  @Get()
  findAll() {
    return this.usershiftService.findAll();
  }

  @Get(':userId')
  find(@Param('userId') userId: string) {
    return this.usershiftService.findUserId(+userId);
  }

  @Get(':shiftId')
  findByShift(@Param('shiftId') shiftId: string) {
    return this.usershiftService.findShiftId(+shiftId);
  }

  @Patch(':userId')
  update(@Param('userId') userId: string, @Body() updateUsershiftDto: UpdateUsershiftDto) {
    return this.usershiftService.updateUserId(+userId, updateUsershiftDto);
  }

  @Patch(':shiftId')
  updateByShift(@Param('shiftId') shiftId: string, @Body() updateUsershiftDto: UpdateUsershiftDto) {
    return this.usershiftService.updateShiftId(+shiftId, updateUsershiftDto);
  }

  @Delete(':userId')
  removeUserId(@Param('userId') userId: string) {
    return this.usershiftService.removeUserId(+userId);
  }

  @Delete(':shiftId')
  removeByShift(@Param('shiftId') shiftId: string) {
    return this.usershiftService.removeShiftId(+shiftId);
  }
}
