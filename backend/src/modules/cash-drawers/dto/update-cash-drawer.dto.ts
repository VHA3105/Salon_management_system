import { PartialType } from '@nestjs/mapped-types';
import { CreateCashDrawerDto } from './create-cash-drawer.dto';

export class UpdateCashDrawerDto extends PartialType(CreateCashDrawerDto) {}
