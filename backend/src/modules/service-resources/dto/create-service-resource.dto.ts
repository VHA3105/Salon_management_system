/* eslint-disable prettier/prettier */
import { ApiProperty } from "@nestjs/swagger";
import { IsInt, IsNotEmpty } from "class-validator";

export class CreateServiceResourceDto {

    @ApiProperty({ example: 1, description: 'ID của dịch vụ' })
    @IsInt()
    @IsNotEmpty()
    serviceId: number;

    @ApiProperty({ example: 1, description: 'ID của tài nguyên' })
    @IsInt()
    @IsNotEmpty()
    resourceId: number;
}
