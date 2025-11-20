/* eslint-disable prettier/prettier */
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsDateString, IsNumber, IsString, IsOptional, IsInt, Min, ValidateNested, IsNotEmpty, IsArray, IsArray } from 'class-validator';
import { Type } from 'class-transformer';
import { CreateBillDetailDto } from '../dto/create-bill-detail.dto';

export class CreateBillDto {
    @ApiPropertyOptional()
    @IsInt()
    @IsNotEmpty()
    userId: number;

    @ApiProperty()
    @IsInt()
    @IsOptional()
    customerId?: number;

    @ApiProperty()
    @IsString()
    @IsOptional()
    nameUser: string;

    @ApiProperty()
    @IsNumber()
    totalPayment: number;

    @IsArray()
    @ValidateNested({ each: true })
    @Type(() => CreateBillDetailDto)
    details: CreateBillDetailDto[];
}
