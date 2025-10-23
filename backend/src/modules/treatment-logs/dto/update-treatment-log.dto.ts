import { PartialType } from '@nestjs/mapped-types';
import { CreateTreatmentLogDto } from './create-treatment-log.dto';

export class UpdateTreatmentLogDto extends PartialType(CreateTreatmentLogDto) {}
