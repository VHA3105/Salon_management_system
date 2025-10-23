/* eslint-disable prettier/prettier */
import { Body, Controller, Post, Get, UseGuards, Request } from '@nestjs/common';
import { AuthService } from './auth.service';
import { RegisterDto } from './dto/register.dto';
import { LoginDto } from './dto/login.dto';
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth, ApiUnauthorizedResponse, ApiCreatedResponse } from '@nestjs/swagger';
import { JwtAuthGuard } from './jwt-auth.guard';

@ApiTags('auth')
@Controller('auth')
export class AuthController {
    constructor(private authService: AuthService) { }

    @ApiOperation({ summary: 'Register a new user' })
    @ApiCreatedResponse({
        description: 'Registration successful',
        schema: {
            example: {
                message: 'Registration successful',
                user: { id: 1, email: 'user@example.com', name: 'User', role: 'Admin' }
            }
        }
    })
    @ApiResponse({ status: 400, description: 'Validation error' })
    @Post('register')
    register(@Body() dto: RegisterDto) {
        return this.authService.register(dto);
    }

    @ApiOperation({ summary: 'Login and receive JWT token' })
    @ApiResponse({
        status: 200,
        description: 'Login successful',
        schema: {
            example: { message: 'Login successful', token: 'Bearer <jwt-token>' }
        }
    })
    @ApiUnauthorizedResponse({ description: 'Invalid credentials' })
    @Post('login')
    login(@Body() dto: LoginDto) {
        return this.authService.login(dto);
    }

    @ApiOperation({ summary: 'Get current user (protected)' })
    @ApiBearerAuth('access-token')
    @ApiUnauthorizedResponse({ description: 'Unauthorized' })
    @UseGuards(JwtAuthGuard)
    @Get('me')
    me(@Request() req) {
        return req.user;
    }
}
