/* eslint-disable prettier/prettier */
import { ApiProperty } from "@nestjs/swagger";
import { IsDate, IsNotEmpty, IsNumber } from "class-validator";

export class CreateStockReceiptDto {

    @ApiProperty({ example: 1, description: 'ID of the product being received into stock' })
    @IsNotEmpty()
    @IsNumber()
    productId: number;

    @ApiProperty({ example: 100, description: 'Quantity of the product being received' })
    @IsNotEmpty()
    @IsNumber()
    importQuantity: number;

    @ApiProperty({ example: '2024-04-27T00:00:00Z', description: 'Date when the product was received' })
    @IsNotEmpty()
    @IsDate()
    dateEntry: Date;

    @ApiProperty({ example: 25.50, description: 'Original price of the product' })
    @IsNotEmpty()
    @IsNumber()
    priceOriginal: number;

    @ApiProperty({ example: '2025-04-27T00:00:00Z', description: 'Expiration date of the product' })
    @IsNotEmpty()
    @IsDate()
    exDate: Date;
}
