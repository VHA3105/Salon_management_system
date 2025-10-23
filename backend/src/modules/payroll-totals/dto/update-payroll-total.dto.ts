import { PartialType } from '@nestjs/mapped-types';
import { CreatePayrollTotalDto } from './create-payroll-total.dto';

export class UpdatePayrollTotalDto extends PartialType(CreatePayrollTotalDto) {}
