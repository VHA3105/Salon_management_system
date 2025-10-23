import { PartialType } from '@nestjs/mapped-types';
import { CreateConsumptionLogDto } from './create-consumption-log.dto';

export class UpdateConsumptionLogDto extends PartialType(CreateConsumptionLogDto) {}
