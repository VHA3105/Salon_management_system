import { Optional } from "@nestjs/common/decorators/core/optional.decorator";
import { IsDate, IsNotEmpty, isNumber } from "class-validator";
import { ApiProperty } from "@nestjs/swagger";
export class CreateUsershiftDto {
    @IsNotEmpty()
    @isNumber()
    @ApiProperty()
    userId: number;

    @IsNotEmpty()
    @isNumber()
    @ApiProperty()
    shiftId: number;

    @Optional()
    @IsDate()
    @ApiProperty()
    DayApply?: Date;
}
