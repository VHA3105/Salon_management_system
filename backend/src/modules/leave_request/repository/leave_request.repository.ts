/* eslint-disable prettier/prettier */
import { PrismaService } from "../../../database/prisma.service";
import { Injectable } from "@nestjs/common";
import { CreateLeaveRequestDto } from "../dto/create-leave_request.dto";
import { UpdateLeaveRequestDto } from "../dto/update-leave_request.dto";
@Injectable()
export class LeaveRequestRepository {
    constructor(private readonly prisma: PrismaService) { }

    findByUseranDate(userId: number, startDate: string, endDate: string) {
        return this.prisma.leaveRequest.findFirst({
            where: {
                userId,
                OR: [
                    { startDate: { lte: new Date(endDate), gte: new Date(startDate) } },
                    { endDate: { lte: new Date(endDate), gte: new Date(startDate) } },
                ],
            },
        });
    }

    createRequest(data: CreateLeaveRequestDto & { userId: number }) {
        return this.prisma.leaveRequest.create({
            data: {
                userId: data.userId,
                leaveTypeId: data.leaveTypeId,
                startDate: new Date(data.startDate),
                endDate: new Date(data.endDate),
                reason: data.reason,
                status: 'pending',
            },
        });
    }

    findAll() {
        return this.prisma.leaveRequest.findMany({
            include: { user: true, leaveType: true },
        });
    }

    findById(id: number) {
        return this.prisma.leaveRequest.findUnique({
            where: { id },
            include: { user: true, leaveType: true },
        });
    }

    updateStatus(id: number, data: UpdateLeaveRequestDto) {
        return this.prisma.leaveRequest.update({
            where: { id },
            data: {
                status: data.status,
            },
        });
    }
}
