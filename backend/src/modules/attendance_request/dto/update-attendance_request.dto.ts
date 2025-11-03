import { PartialType } from '@nestjs/mapped-types';
import { CreateAttendanceRequestDto } from './create-attendance_request.dto';

export class UpdateAttendanceRequestDto extends PartialType(CreateAttendanceRequestDto) {}
