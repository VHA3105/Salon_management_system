/* eslint-disable prettier/prettier */
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsDateString, IsEnum, IsInt, IsNotEmpty, IsOptional, IsString } from 'class-validator';
import { Type } from 'class-transformer';

export enum AttendanceRequestType {
    CORRECTION = 'correction',
    LATE = 'late',
    EARLY = 'early',
    OTHER = 'other',
}

export class CreateAttendanceRequestDto {
    @ApiProperty({ description: 'User id' })
    @Type(() => Number)
    @IsInt()
    userId: number;

    @ApiPropertyOptional({ description: 'Related timelog id (optional)' })
    @IsOptional()
    @Type(() => Number)
    @IsInt()
    logId?: number;

    @ApiProperty({ description: 'Type of request', enum: AttendanceRequestType })
    @IsEnum(AttendanceRequestType)
    @IsNotEmpty()
    typeRequest: AttendanceRequestType;

    @ApiPropertyOptional({ description: 'Original check-in time (ISO string)' })
    @IsOptional()
    @IsDateString()
    oldCheckIn?: string;

    @ApiPropertyOptional({ description: 'Requested new check-in time (ISO string)' })
    @IsOptional()
    @IsDateString()
    newCheckIn?: string;

    @ApiPropertyOptional({ description: 'Original check-out time (ISO string)' })
    @IsOptional()
    @IsDateString()
    oldCheckOut?: string;

    @ApiPropertyOptional({ description: 'Requested new check-out time (ISO string)' })
    @IsOptional()
    @IsDateString()
    newCheckOut?: string;

    @ApiPropertyOptional({ description: 'Reason for the request' })
    @IsOptional()
    @IsString()
    reason?: string;
}

