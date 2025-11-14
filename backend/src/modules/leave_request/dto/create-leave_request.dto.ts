/* eslint-disable prettier/prettier */
import { IsInt, IsDateString, IsOptional, IsString } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
export class CreateLeaveRequestDto {
    @ApiProperty()
    @IsInt()
    leaveTypeId: number;

    @ApiProperty()
    @IsDateString()
    startDate: string;

    @ApiProperty()
    @IsDateString()
    endDate: string;

    @ApiProperty()
    @IsString()
    status: string;

    @ApiPropertyOptional()
    @IsOptional()
    @IsString()
    reason?: string;
}
