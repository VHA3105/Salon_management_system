import { PartialType } from '@nestjs/mapped-types';
import { CreateBillDetailDto } from '../../bills/dto/create-bill-detail.dto';

export class UpdateBillDetailDto extends PartialType(CreateBillDetailDto) { }
