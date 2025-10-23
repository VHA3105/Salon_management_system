/* eslint-disable prettier/prettier */
import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsNumber, IsInt, IsString } from 'class-validator';

export class CreateServiceDto {
    @ApiProperty()
    @IsNotEmpty()
    @IsString()
    serviceName: string;

    @ApiProperty()
    @IsNumber()
    price: number;

    @ApiProperty()
    @IsInt()
    bufferTime: number;
}
