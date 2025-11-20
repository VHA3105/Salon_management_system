/* eslint-disable prettier/prettier */
import { ApiProperty } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import {
    IsArray,
    IsEnum,
    IsInt,
    IsNotEmpty,
    IsNumber,
    IsOptional,
    IsString,
    ValidateNested,
    Min
} from 'class-validator'
export enum ItemType {
    PRODUCT = 'PRODUCT',
    SERVICE = 'SERVICE',
    PLAN = 'PLAN',
};
export class CreateBillDetailDto {

    @ApiProperty({ description: 'ID của sản phẩm/dịch vụ/gói cước' })
    @IsInt()
    @IsNotEmpty()
    itemId: number;

    @ApiProperty({ description: 'Loại sản phẩm/dịch vụ/gói cước' })
    @IsEnum(ItemType, { message: 'typeItem phải là PRODUCT, SERVICE hoặc PLAN' })
    typeItem: ItemType;

    @ApiProperty({ description: 'Giá của sản phẩm/dịch vụ/gói cước' })
    @IsNumber()
    @Min(0)
    price: number;

    @ApiProperty({ description: 'Giảm giá của sản phẩm/dịch vụ/gói cước' })
    @IsNumber()
    @IsOptional()
    @Min(0)
    discountPercent?: number;
}

