/* eslint-disable prettier/prettier */
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsNotEmpty, IsNumber, IsOptional, IsString, Min } from 'class-validator';

export class CreateServiceDto {
    @ApiProperty({ description: 'Tên dịch vụ' })
    @IsString()
    @IsNotEmpty()
    name: string;

    @ApiProperty({ description: 'Giá dịch vụ' })
    @IsNumber()
    @Min(0)
    price: number;

    @ApiProperty({ description: 'Thời lượng (phút)' })
    @IsNumber()
    @Min(0)
    bufferTime: number;

    @ApiPropertyOptional({ description: 'Mô tả dịch vụ' })
    @IsOptional()
    @IsString()
    description?: string;

    @ApiPropertyOptional({ description: 'Trạng thái kích hoạt' })
    @IsOptional()
    isActive?: boolean;
}
