import { PartialType } from '@nestjs/mapped-types';
import { CreateTreatmentLogDto } from './create-treatment-log.dto';
import { Optional } from '@nestjs/common/decorators/core/optional.decorator';

export class UpdateTreatmentLogDto extends PartialType(CreateTreatmentLogDto) {

    @Optional()
    noteKTV?: string | undefined;

    @Optional()
    photo?: Buffer | undefined;


}
