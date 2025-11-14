/* eslint-disable prettier/prettier */
import { IsNumber } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';
export class CreateTimeLogDto {

    @ApiProperty()
    @IsNumber()
    shiftId: number;
}
