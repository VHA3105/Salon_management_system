import { PartialType } from '@nestjs/mapped-types';
import { CreateBillDto } from './create-bill.dto';
import { IsOptional } from 'class-validator/types/decorator/common/IsOptional';
import { IsString } from 'class-validator/types/decorator/typechecker/IsString';
import { ApiProperty } from '@nestjs/swagger/dist/decorators/api-property.decorator';

export class UpdateBillDto extends PartialType(CreateBillDto) {

    @ApiProperty()
    @IsString()
    @IsOptional()
    status: string;
}
