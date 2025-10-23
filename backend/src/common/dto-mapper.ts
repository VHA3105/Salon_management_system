// Utility functions to map Prisma model -> response DTO (strip sensitive fields)
export const toUserDto = (user: any) => {
    if (!user) return null;
    return {
        id: user.id,
        email: user.email,
        name: user.name,
        phone: user.phone ?? null,
        role: user.role?.name ?? null,
    };
};

export const toServiceDto = (svc: any) => {
    if (!svc) return null;
    return {
        id: svc.id,
        serviceName: svc.serviceName ?? svc.Service_Name ?? svc.name,
        price: Number(svc.price),
        bufferTime: svc.bufferTime ?? svc.BufferTime ?? svc.buffer_time,
    };
};

export const toCustomerDto = (c: any) => {
    if (!c) return null;
    return {
        id: c.id,
        nameCustomer: c.nameCustomer ?? c.Name_Customer ?? c.name,
        phone: c.phone,
        address: c.address ?? c.Address ?? null,
    };
};