import { IsNumber, IsDateString, IsNotEmpty } from 'class-validator';

export class CreateUsershiftDto {
    @IsNumber()
    userId: number;

    @IsNumber()
    shiftId: number;

    @IsDateString()
    @IsNotEmpty()
    dayApply: string; // hoặc Date, nhưng thường truyền ISO string
}
