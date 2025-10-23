/* eslint-disable @typescript-eslint/no-unsafe-call */
/* eslint-disable prettier/prettier */
import { Test, TestingModule } from '@nestjs/testing';
import { UnauthorizedException } from '@nestjs/common';
import { AuthService } from './auth.service';
import * as bcrypt from 'bcrypt';

// Mock toàn bộ bcrypt để tránh "Cannot redefine property"
jest.mock('bcrypt', () => ({
  hash: jest.fn(),
  compare: jest.fn(),
}));

describe('AuthService', () => {
  let service: AuthService;

  const prismaMock = {
    user: {
      findUnique: jest.fn(),
      create: jest.fn(),
    },
  } as any;

  const jwtMock = {
    sign: jest.fn().mockReturnValue('signed-token'),
  } as any;

  const authRepoMock = {
    findByEmail: jest.fn(),
    register: jest.fn(),
    findById: jest.fn(),
  } as any;

  beforeEach(() => {
    jest.clearAllMocks();
    service = new AuthService(prismaMock, jwtMock, authRepoMock);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });

  describe('register', () => {
    it('should throw if email already registered', async () => {
      authRepoMock.findByEmail.mockResolvedValue({ id: 1, email: 'a@b.com' });

      await expect(
        service.register({ email: 'a@b.com', password: 'p', name: 'n', roleId: 1 } as any),
      ).rejects.toBeInstanceOf(UnauthorizedException);

      expect(authRepoMock.findByEmail).toHaveBeenCalledWith('a@b.com');
    });

    it('should create user and return safe payload', async () => {
      authRepoMock.findByEmail.mockResolvedValue(null);
      (bcrypt.hash as jest.Mock).mockResolvedValue('hashed-pass');
      authRepoMock.register.mockResolvedValue({
        id: 2,
        email: 'new@b.com',
        name: 'new',
        role: { name: 'Admin' },
      });

      const result = await service.register({
        email: 'new@b.com',
        password: 'p',
        name: 'new',
        roleId: 1,
      } as any);

      expect(bcrypt.hash).toHaveBeenCalledWith('p', 10);
      expect(authRepoMock.register).toHaveBeenCalled();
      expect(result).toEqual({
        message: 'Registration successful',
        user: { id: 2, email: 'new@b.com', name: 'new', role: 'Admin' },
      });
    });
  });

  describe('login', () => {
    it('should throw if email not found', async () => {
      authRepoMock.findByEmail.mockResolvedValue(null);

      await expect(service.login({ email: 'no@b.com', password: 'p' } as any)).rejects.toBeInstanceOf(
        UnauthorizedException,
      );
    });

    it('should throw if password incorrect', async () => {
      authRepoMock.findByEmail.mockResolvedValue({ id: 1, email: 'a@b.com', password: 'hash', role: { name: 'R' } });
      (bcrypt.compare as jest.Mock).mockResolvedValue(false);

      await expect(service.login({ email: 'a@b.com', password: 'wrong' } as any)).rejects.toBeInstanceOf(
        UnauthorizedException,
      );
      expect(bcrypt.compare).toHaveBeenCalledWith('wrong', 'hash');
    });

    it('should return token when credentials valid', async () => {
      authRepoMock.findByEmail.mockResolvedValue({ id: 3, email: 'ok@b.com', password: 'hash', role: { name: 'User' } });
      (bcrypt.compare as jest.Mock).mockResolvedValue(true);

      const res = await service.login({ email: 'ok@b.com', password: 'right' } as any);

      expect(bcrypt.compare).toHaveBeenCalledWith('right', 'hash');
      expect(jwtMock.sign).toHaveBeenCalledWith({ sub: 3, email: 'ok@b.com', role: 'User' });
      expect(res).toEqual({ message: 'Login successful', token: 'signed-token' });
    });
  });
});
