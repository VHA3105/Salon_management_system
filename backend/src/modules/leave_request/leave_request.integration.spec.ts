import { Test, TestingModule } from '@nestjs/testing';
import { LeaveRequestService } from './leave_request.service';
import { LeaveRequestModule } from './leave_request.module';
import { PrismaService } from '../../database/prisma.service';
import { CreateLeaveRequestDto } from './dto/create-leave_request.dto';
import { UpdateLeaveRequestDto } from './dto/update-leave_request.dto';

describe('LeaveRequestModule (integration)', () => {
    let service: LeaveRequestService;

    // improved fake prisma with findFirst implementation
    const makeFakePrisma = () => {
        let db: any[] = [];
        let idCounter = 1;

        const toDate = (v?: any) => (v ? new Date(v) : null);

        return {
            leaveRequest: {
                create: async ({ data }: { data: any }) => {
                    const record = { id: idCounter++, ...data };
                    db.push(record);
                    return record;
                },
                findMany: async ({ where }: { where?: any } = {}) => {
                    if (!where) return [...db];
                    if (where.userId !== undefined) return db.filter((r) => r.userId === where.userId);
                    return db;
                },
                findUnique: async ({ where }: { where: any }) => {
                    return db.find((r) => r.id === where.id) ?? null;
                },
                findFirst: async ({ where }: { where: any }) => {
                    // support repository's findByUseranDate(userId, startDate, endDate)
                    if (where && where.userId !== undefined && where.OR && Array.isArray(where.OR)) {
                        const userId = where.userId;
                        const or = where.OR;
                        // expect OR contains conditions for overlapping dates; repo passes startDate/endDate strings
                        const start = toDate(or.find((o: any) => o.startDate)?.startDate ?? where.startDate);
                        const end = toDate(or.find((o: any) => o.endDate)?.endDate ?? where.endDate);

                        for (const r of db) {
                            if (r.userId !== userId) continue;
                            const rStart = toDate(r.startDate);
                            const rEnd = toDate(r.endDate);
                            if (!rStart || !rEnd || !start || !end) continue;
                            // check overlap: rStart <= end && rEnd >= start
                            if (rStart <= end && rEnd >= start) return r;
                        }
                        return null;
                    }

                    // fallback: simple match by any field in where
                    if (where && where.id !== undefined) return db.find((r) => r.id === where.id) ?? null;
                    return db[0] ?? null;
                },
                update: async ({ where, data }: { where: any; data: any }) => {
                    const idx = db.findIndex((r) => r.id === where.id);
                    if (idx === -1) return null;
                    db[idx] = { ...db[idx], ...data };
                    return db[idx];
                },
                delete: async ({ where }: { where: any }) => {
                    const idx = db.findIndex((r) => r.id === where.id);
                    if (idx === -1) return null;
                    const [removed] = db.splice(idx, 1);
                    return removed;
                },
                __reset: () => {
                    db = [];
                    idCounter = 1;
                },
                __dump: () => [...db],
            },
        };
    };

    const fakePrisma = makeFakePrisma();

    beforeAll(async () => {
        const module: TestingModule = await Test.createTestingModule({
            imports: [LeaveRequestModule],
        })
            .overrideProvider(PrismaService)
            .useValue(fakePrisma)
            .compile();

        service = module.get<LeaveRequestService>(LeaveRequestService);
    });

    afterEach(() => {
        fakePrisma.leaveRequest.__reset();
    });

    it('createRequest -> should create and return created leave request', async () => {
        const dto: CreateLeaveRequestDto = {
            leaveTypeId: 2,
            startDate: '2025-12-01',
            endDate: '2025-12-03',
            reason: 'personal',
            status: 'pending',
        } as any;

        const created = await service.createRequest(dto, 7);
        expect(created).toBeDefined();
        expect(created.id).toBeDefined();
        expect(created.userId).toEqual(7);
        expect(created.leaveTypeId).toEqual(dto.leaveTypeId);
    });

    it('getAllRequests -> returns list including created items', async () => {
        const dto: CreateLeaveRequestDto = {
            leaveTypeId: 1,
            startDate: '2025-11-10',
            endDate: '2025-11-11',
            reason: 'x',
            status: 'pending',
        } as any;
        await service.createRequest(dto, 3);
        const all = await service.findAllRequests();
        expect(Array.isArray(all)).toBe(true);
        expect(all.length).toBe(1);
        expect(all[0].userId).toBe(3);
    });

    it('findRequestById -> returns the correct item', async () => {
        const dto: CreateLeaveRequestDto = {
            leaveTypeId: 5,
            startDate: '2025-10-01',
            endDate: '2025-10-02',
            reason: 'y',
            status: 'pending',
        } as any;
        const created = await service.createRequest(dto, 11);
        const found = await service.findRequestById(created.id);
        expect(found).toBeDefined();
        expect(found.id).toEqual(created.id);
    });

    it('updateRequest -> updates status and returns updated object', async () => {
        const dto: CreateLeaveRequestDto = {
            leaveTypeId: 9,
            startDate: '2025-09-01',
            endDate: '2025-09-02',
            reason: 'z',
            status: 'pending',
        } as any;
        const created = await service.createRequest(dto, 21);
        const updateDto: UpdateLeaveRequestDto = { status: 'approved' } as any;
        const updated = await service.updateRequest(created.id, updateDto);
        expect(updated).toBeDefined();
        expect(updated.status).toEqual(updateDto.status);
    });
});