import { Test, TestingModule } from '@nestjs/testing';
import { UsershiftService } from './usershift.service';

describe('UsershiftService', () => {
  let service: UsershiftService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [UsershiftService],
    }).compile();

    service = module.get<UsershiftService>(UsershiftService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});
