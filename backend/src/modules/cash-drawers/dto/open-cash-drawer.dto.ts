import { IsNumber, Min, IsNotEmpty } from 'class-validator';
import { Type } from 'class-transformer';
import { ApiProperty } from '@nestjs/swagger';

export class OpenShiftDto {
    @ApiProperty({ description: 'Tiền lẻ có sẵn trong két khi bắt đầu', example: 50000 })
    @IsNumber()
    @Min(0)
    @Type(() => Number)
    @IsNotEmpty()
    firstShift: number; // Tiền lẻ có sẵn trong két khi bắt đầu
}