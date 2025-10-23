import { PartialType } from '@nestjs/mapped-types';
import { CreateServiceResourceDto } from './create-service-resource.dto';

export class UpdateServiceResourceDto extends PartialType(CreateServiceResourceDto) {}
