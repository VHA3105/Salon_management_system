/* eslint-disable prettier/prettier */
import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../../database/prisma.service';
import { CreateAttendanceRequestDto } from '../dto/create-attendance_request.dto';

@Injectable()
export class AttendanceRequestRepository {
    constructor(private prisma: PrismaService) { }

    createRequest(data: CreateAttendanceRequestDto, userId: number) {
        return this.prisma.attendanceRequest.create({ data: { ...data, userId, status: 'Pending' } });
    }

    getMyRequests(userId: number) {
        return this.prisma.attendanceRequest.findMany({
            where: { userId },
            include: { timeLog: true },
            orderBy: { id: 'desc' },
        });
    }

    getAllRequests() {
        return this.prisma.attendanceRequest.findMany();
    }

    findById(id: number) {
        return this.prisma.attendanceRequest.findUnique({ where: { id } });
    }

    approveRequest(id: number, adminId: number) {
        return this.prisma.attendanceRequest.update({
            where: { id },
            data: {
                status: 'Approved',
                approvedBy: adminId,
                approvedAt: new Date().toISOString(),
            },
        });
    }

    rejectRequest(id: number, adminId: number) {
        return this.prisma.attendanceRequest.update({
            where: { id },
            data: {
                status: 'Rejected',
                approvedBy: adminId,
                approvedAt: new Date().toISOString(),
            },
        });
    }

    deleteRequest(id: number) {
        return this.prisma.attendanceRequest.delete({
            where: { id, status: 'Pending' },
        });
    }
}