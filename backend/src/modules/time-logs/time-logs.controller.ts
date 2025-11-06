/* eslint-disable prettier/prettier */
import { Controller, Get, Post, Body, Patch, Param, Delete, Req, Query } from '@nestjs/common';
import { TimeLogsService } from './time-logs.service';
import { CreateTimeLogDto } from './dto/create-time-log.dto';
import { UpdateTimeLogDto } from './dto/update-time-log.dto';

@Controller('time-logs')
export class TimeLogsController {
  constructor(private readonly timeLogsService: TimeLogsService) { }

  @Post('/checkin/:shiftId')
  checkin(@Param('shiftId') shiftId: number, @Req() req: any) {
    const userId = req.user.id;
    return this.timeLogsService.checkin(userId, shiftId);
  }

  @Post('/checkout/:shiftId')
  checkout(@Param('shiftId') shiftId: number, @Req() req: any) {
    const userId = req.user.id;
    return this.timeLogsService.checkout(userId, shiftId);
  }

  @Get()
  findAll(@Query() filters: any) {
    return this.timeLogsService.getAllLogs(filters);
  }

  @Get('me')
  findMyLogs(@Query('from') from: string, @Query('to') to: string, @Req() req) {
    const userId = req.user.id;
    return this.timeLogsService.getMyLogs(userId, new Date(from), new Date(to));
  }

  @Patch(':id')
  update(@Param('id') id: string, @Body() updateTimeLogDto: UpdateTimeLogDto) {
    return this.timeLogsService.updateLog(+id, updateTimeLogDto);
  }

  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.timeLogsService.deleteLog(+id);
  }

  @Get('/qr/:shiftId')
  generateQr(@Param('shiftId') shiftId: number) {
    return this.timeLogsService.generateQrForShift(shiftId);
  }
}
