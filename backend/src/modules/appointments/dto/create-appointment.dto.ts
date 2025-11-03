import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsDateString, IsInt, IsOptional, IsString } from 'class-validator';
import { Type } from 'class-transformer';

export class CreateAppointmentDto {
    @ApiProperty()
    @IsDateString()
    startTime: string;

    @ApiPropertyOptional()
    @IsOptional()
    @IsDateString()
    endTime?: string;

    @ApiPropertyOptional()
    @IsOptional()
    @IsDateString()
    checkInTime?: string;

    @ApiPropertyOptional()
    @IsOptional()
    @IsDateString()
    checkOutTime?: string;

    @ApiProperty()
    @IsString()
    status: string;

    @ApiProperty()
    @Type(() => Number)
    @IsInt()
    serviceId: number;

    @ApiProperty()
    @Type(() => Number)
    @IsInt()
    customerId: number;

    @ApiPropertyOptional()
    @IsOptional()
    @Type(() => Number)
    @IsInt()
    ktvId?: number;

    @ApiPropertyOptional()
    @IsOptional()
    @Type(() => Number)
    @IsInt()
    resourceId?: number;
}
