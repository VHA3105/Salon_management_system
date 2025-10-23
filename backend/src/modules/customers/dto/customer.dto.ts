import { ApiProperty } from '@nestjs/swagger';

export class CustomerDto {
    @ApiProperty()
    id: number;

    @ApiProperty()
    nameCustomer: string;

    @ApiProperty()
    phone: string;

    @ApiProperty({ required: false })
    address?: string;
}