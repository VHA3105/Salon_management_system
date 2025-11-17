/* eslint-disable prettier/prettier */
import { ApiProperty } from '@nestjs/swagger/dist/decorators/api-property.decorator';
import { IsEmail, IsNotEmpty } from 'class-validator';

export class RegisterDto {

    @ApiProperty({ example: 'user@example.com', description: 'Email address of the user' })
    @IsEmail()
    @IsNotEmpty()
    email: string;

    @ApiProperty({ example: 'strongPassword123', description: 'Password of the user' })
    @IsNotEmpty()
    password: string;

    @ApiProperty({ example: 'John Doe', description: 'Name of the user' })
    @IsNotEmpty()
    name: string;

    @ApiProperty({ example: '123 Main St', description: 'Address of the user' })
    @IsNotEmpty()
    address?: string;

    @ApiProperty({ example: '123-456-7890', description: 'Phone number of the user' })
    @IsNotEmpty()
    phone?: string;

    @ApiProperty({ example: 2, description: 'Role ID of the user' })
    @IsNotEmpty()
    roleId: number;
}