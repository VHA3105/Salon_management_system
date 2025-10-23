/* eslint-disable prettier/prettier */
import { ApiProperty } from '@nestjs/swagger';

export class ServiceDto {
    @ApiProperty()
    id: number;

    @ApiProperty()
    serviceName: string;

    @ApiProperty()
    price: number;

    @ApiProperty()
    bufferTime: number;
}