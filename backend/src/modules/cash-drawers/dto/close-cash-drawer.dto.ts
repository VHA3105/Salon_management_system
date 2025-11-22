import { IsNumber, Min, IsNotEmpty } from 'class-validator';
import { Type } from 'class-transformer';
import { ApiProperty } from '@nestjs/swagger';

export class CloseShiftDto {
    @ApiProperty({ description: 'Tiền thực tế nhân viên đếm được khi chốt két', example: 150000 })
    @IsNumber()
    @Min(0)
    @Type(() => Number)
    @IsNotEmpty()
    lastReal: number; // Tiền thực tế nhân viên đếm được khi chốt két
}