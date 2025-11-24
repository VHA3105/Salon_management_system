/* eslint-disable prettier/prettier */
import { ApiProperty } from "@nestjs/swagger";
import { IsDate, IsNumber, IsOptional } from "class-validator";

export class CreatePayrollTotalDto {

    @ApiProperty({ example: 1, description: 'Employee ID' })
    @IsNumber()
    userId: number;

    @ApiProperty({ example: "1-2023-04-01", description: 'Date of the payroll period' })
    @IsDate()
    timePayroll: Date;

    @ApiProperty({ example: 5000, description: 'Basic salary amount' })
    @IsNumber()
    salaryBasic: number;

    @ApiProperty({ example: 1000, description: 'Bonus amount' })
    @IsNumber()
    @IsOptional()
    sumBonus: number;
}
