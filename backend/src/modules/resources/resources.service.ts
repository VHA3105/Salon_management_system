import { Injectable } from '@nestjs/common';
import { CreateResourceDto } from './dto/create-resource.dto';
import { UpdateResourceDto } from './dto/update-resource.dto';
import { PrismaService } from 'src/database/prisma.service';
@Injectable()
export class ResourcesService {
  constructor(private prisma: PrismaService) { }

  create(data: CreateResourceDto) {
    return this.prisma.resource.create({ data });
  }

  findAll() {
    return this.prisma.resource.findMany();
  }

  findOne(id: number) {
    return this.prisma.resource.findUnique({ where: { id } });
  }

  update(id: number, updateResourceDto: UpdateResourceDto) {
    return this.prisma.resource.update({
      where: { id },
      data: updateResourceDto,
    });
  }

  remove(id: number) {
    return this.prisma.resource.delete({ where: { id } });
  }
}
