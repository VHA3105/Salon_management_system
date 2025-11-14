/* eslint-disable prettier/prettier */
import { ApiProperty, ApiPropertyOptional } from "@nestjs/swagger";
import {
    IsString,
    IsBoolean,
    IsInt,
    IsDateString,
    IsNotEmpty,
    IsOptional,
    Min,
} from "class-validator";
import { Type } from "class-transformer";

export class CreateShiftDto {
    @ApiProperty()
    @IsString()
    @IsNotEmpty()
    name: string; // matches prisma Shift.name

    @ApiProperty({ description: "Start time (ISO or time string)" })
    @IsDateString()
    startTime: string; // matches prisma Shift.startTime

    @ApiProperty({ description: "End time (ISO or time string)" })
    @IsDateString()
    endTime: string; // matches prisma Shift.endTime

    @ApiPropertyOptional()
    @IsOptional()
    @Type(() => Number)
    @IsInt()
    @Min(0)
    breakMinutes?: number; // matches prisma Shift.breakMinutes

    @ApiPropertyOptional()
    @IsOptional()
    @IsBoolean()
    isOvertime?: boolean; // matches prisma Shift.isOvertime
}
