/* eslint-disable prettier/prettier */
import { ApiProperty } from "@nestjs/swagger/dist/decorators/api-property.decorator";
import { IsNotEmpty, IsInt, IsNumber, IsPositive } from 'class-validator';

export class CreateConsumptionLogDto {
    @ApiProperty({ example: 1, description: 'ID của sản phẩm' })
    @IsInt()
    @IsNotEmpty()
    productId: number;

    @ApiProperty({ example: 2, description: 'Số lượng sản phẩm đã sử dụng' })
    @IsNumber()
    @IsPositive()
    numberUsed: number;
}
