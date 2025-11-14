import { IsInt, IsPositive, IsDate, IsOptional } from 'class-validator';
export class CreateTreatmentPlanDto {
    @IsInt()
    customerId: number;

    @IsInt()
    serviceId: number;

    @IsInt()
    @IsPositive()
    sumTime: number;

    @IsOptional()
    @IsDate()
    exDate?: Date;
}
