import { PartialType } from '@nestjs/mapped-types';
import { CreateUsershiftDto } from './create-usershift.dto';

export class UpdateUsershiftDto extends PartialType(CreateUsershiftDto) {}
