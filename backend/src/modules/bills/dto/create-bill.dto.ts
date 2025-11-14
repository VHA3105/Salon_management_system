import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsDateString, IsNumber, IsString, IsOptional } from 'class-validator';
import { Type } from 'class-transformer';

export class CreateBillDto {
    @ApiPropertyOptional()
    @IsOptional()
    @Type(() => Number)
    customerId?: number;

    @ApiProperty()
    @Type(() => Number)
    @IsNumber()
    userId: number;

    @ApiProperty()
    @IsString()
    nameUser: string;

    @ApiProperty()
    @IsDateString()
    dateEst: string;

    @ApiProperty()
    @Type(() => Number)
    @IsNumber()
    totalValue: number;

    @ApiProperty()
    @Type(() => Number)
    @IsNumber()
    totalPayment: number;

    @ApiProperty()
    @IsString()
    status: string;
}
