/* eslint-disable prettier/prettier */
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsInt, IsNotEmpty, IsOptional, IsString, Min } from 'class-validator';
import { Type } from 'class-transformer';

export class CreateProductDto {
    @ApiProperty({ description: 'Product name' })
    @IsString()
    @IsNotEmpty()
    name: string; // matches prisma Product.name

    @ApiPropertyOptional({ description: 'Calculation unit' })
    @IsOptional()
    @IsString()
    calculation?: string; // matches prisma Product.calculation

    @ApiPropertyOptional({ description: 'Minimum threshold' })
    @IsOptional()
    @Type(() => Number)
    @IsInt()
    @Min(0)
    minThreshold?: number; // matches prisma Product.minThreshold
}
