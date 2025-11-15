/* eslint-disable prettier/prettier */
import { Optional } from "@nestjs/common/decorators/core/optional.decorator";
import { ApiProperty } from "@nestjs/swagger/dist/decorators/api-property.decorator";
import { IsNotEmpty, IsNumber } from "class-validator";
import { CreateConsumptionLogDto } from "src/modules/consumption-logs/dto/create-consumption-log.dto";

export class CreateTreatmentLogDto {
    @ApiProperty()
    @IsNotEmpty()
    @IsNumber()
    appointmentId: number;

    @ApiProperty()
    @IsNotEmpty()
    @IsNumber()
    treatmentPlanId: number;

    @ApiProperty()
    @Optional()
    noteKTV: string;

    @ApiProperty()
    @Optional()
    photo: Buffer;

    @ApiProperty({ type: [CreateConsumptionLogDto], required: false })
    @Optional()
    consumptions: CreateConsumptionLogDto[]

}
