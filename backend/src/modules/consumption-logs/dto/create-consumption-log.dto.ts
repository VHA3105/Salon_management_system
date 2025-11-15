/* eslint-disable prettier/prettier */
import { ApiProperty } from "@nestjs/swagger/dist/decorators/api-property.decorator";
import { Type } from "class-transformer/types/decorators/type.decorator";
import { IsNotEmpty } from "class-validator/types/decorator/common/IsNotEmpty";
import { IsPositive } from "class-validator/types/decorator/number/IsPositive";
import { IsInt } from "class-validator/types/decorator/typechecker/IsInt";
import { IsNumber } from "class-validator/types/decorator/typechecker/IsNumber";

export class CreateConsumptionLogDto {
    @ApiProperty({ example: 1, description: 'ID của sản phẩm' })
    @IsInt()
    @IsNotEmpty()
    productId: number;

    @ApiProperty({ example: 2, description: 'Số lượng sản phẩm đã sử dụng' })
    @IsNumber()
    @IsPositive()
    @Type(() => Number)
    numberUsed: number;
}
