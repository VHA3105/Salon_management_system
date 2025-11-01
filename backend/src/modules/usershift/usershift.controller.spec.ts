import { Test, TestingModule } from '@nestjs/testing';
import { UsershiftController } from './usershift.controller';
import { UsershiftService } from './usershift.service';

describe('UsershiftController', () => {
  let controller: UsershiftController;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [UsershiftController],
      providers: [UsershiftService],
    }).compile();

    controller = module.get<UsershiftController>(UsershiftController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
});
