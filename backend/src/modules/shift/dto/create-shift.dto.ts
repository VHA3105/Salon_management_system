/* eslint-disable prettier/prettier */
import { isNumber, isString } from "class-validator";
import { ApiProperty } from "@nestjs/swagger";
import {
    registerDecorator,
    ValidationOptions,
    ValidatorConstraint,
    ValidatorConstraintInterface,
    ValidationArguments,
    IsString,
    IsBoolean,
    IsInt,
    IsISO8601,
} from "class-validator";

@ValidatorConstraint({ name: "isStartBeforeEnd", async: false })
class IsStartBeforeEndConstraint implements ValidatorConstraintInterface {
    validate(startValue: any, args: ValidationArguments) {
        const obj = args.object as any;
        const endValue = obj[args.constraints[0]]; // property name passed in decorator
        if (!startValue || !endValue) return false;
        const start = new Date(startValue);
        const end = new Date(endValue);
        if (isNaN(start.getTime()) || isNaN(end.getTime())) return false;
        // return true if start is before end
        return start < end;
    }

    defaultMessage(args: ValidationArguments) {
        return `${args.property} must be before ${args.constraints[0]}`;
    }
}

function IsStartBefore(property: string, validationOptions?: ValidationOptions) {
    return function (object: Object, propertyName: string) {
        registerDecorator({
            target: object.constructor,
            propertyName: propertyName,
            options: validationOptions,
            constraints: [property],
            validator: IsStartBeforeEndConstraint,
        });
    };
}

export class CreateShiftDto {
    @ApiProperty()
    @IsString()
    name: string;

    // Expect ISO8601 datetime string; adjust to IsDateString or custom format if needed
    @ApiProperty({ type: String, description: "ISO datetime of start" })
    @IsISO8601()
    @IsStartBefore("timeEnd", { message: "timeStart must be before timeEnd" })
    timeStart: string;

    @ApiProperty({ type: String, description: "ISO datetime of end" })
    @IsISO8601()
    timeEnd: string;

    @ApiProperty()
    @IsInt()
    breakTime: number;

    @ApiProperty()
    @IsBoolean()
    isOvertime: boolean;
}
