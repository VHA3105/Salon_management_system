/* eslint-disable prettier/prettier */
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsInt, IsNotEmpty, IsNumber, IsOptional, IsString, Min } from 'class-validator';

export class CreateProductDto {
    @ApiProperty({ description: 'Tên sản phẩm' })
    @IsString()
    @IsNotEmpty()
    nameProduct: string;

    @ApiProperty({ description: 'Đơn vị tính (ví dụ: pcs, kg)' })
    @IsString()
    @IsNotEmpty()
    calculation: string;

    @ApiPropertyOptional({ description: 'Ngưỡng tồn kho tối thiểu' })
    @IsOptional()
    @IsInt()
    @Min(0)
    minThreshold?: number;

    @ApiPropertyOptional({ description: 'Giá cả (nếu có)' })
    @IsOptional()
    @IsNumber()
    @Min(0)
    price?: number;

    @ApiPropertyOptional({ description: 'Mã SKU hoặc mô tả ngắn' })
    @IsOptional()
    @IsString()
    sku?: string;
}
