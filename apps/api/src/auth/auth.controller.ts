import {
  BadRequestException,
  Body,
  Controller,
  Delete,
  HttpCode,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { z } from 'zod';
import { AuthService } from './auth.service.js';
import { JwtAuthGuard, type AuthRequest } from '../common/guards.js';

const otpRequestSchema = z.object({
  phone: z.string().min(10).max(20),
});

const otpVerifySchema = z.object({
  phone: z.string().min(10).max(20),
  code: z.string().regex(/^\d{6}$/),
  deviceLabel: z.string().max(100).optional(),
  platform: z.enum(['android', 'ios', 'web']).optional(),
  appVersion: z.string().max(40).optional(),
});

const refreshSchema = z.object({
  refreshToken: z.string().min(20),
});

@ApiTags('auth')
@Controller('auth')
export class AuthController {
  constructor(private readonly auth: AuthService) {}

  @Post('otp/request')
  @HttpCode(200)
  @ApiOperation({ summary: 'Request OTP code (rate-limited, E.164 default +91)' })
  async requestOtp(@Body() body: unknown, @Req() req: AuthRequest) {
    const parsed = otpRequestSchema.safeParse(body);
    if (!parsed.success) {
      throw new BadRequestException({ code: 'VALIDATION_ERROR', message: 'Invalid phone payload.', details: parsed.error.issues });
    }
    const result = await this.auth.requestOtp(parsed.data.phone, req.ip ?? 'unknown');
    return { data: result, meta: { isSandboxData: result.isSandbox }, requestId: req.requestId ?? 'unknown' };
  }

  @Post('otp/verify')
  @HttpCode(200)
  @ApiOperation({ summary: 'Verify OTP and issue access + rotating refresh tokens' })
  async verifyOtp(@Body() body: unknown, @Req() req: AuthRequest) {
    const parsed = otpVerifySchema.safeParse(body);
    if (!parsed.success) {
      throw new BadRequestException({ code: 'VALIDATION_ERROR', message: 'Invalid verify payload.', details: parsed.error.issues });
    }
    const result = await this.auth.verifyOtp({
      rawPhone: parsed.data.phone,
      code: parsed.data.code,
      deviceLabel: parsed.data.deviceLabel,
      platform: parsed.data.platform,
      appVersion: parsed.data.appVersion,
      ip: req.ip ?? 'unknown',
      userAgent: req.header('user-agent') ?? 'unknown',
    });
    return { data: result, meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Post('refresh')
  @HttpCode(200)
  @ApiOperation({ summary: 'Rotate refresh token (with family reuse detection)' })
  async refresh(@Body() body: unknown, @Req() req: AuthRequest) {
    const parsed = refreshSchema.safeParse(body);
    if (!parsed.success) {
      throw new BadRequestException({ code: 'VALIDATION_ERROR', message: 'refreshToken required.' });
    }
    const result = await this.auth.refreshTokens(
      parsed.data.refreshToken,
      req.ip ?? 'unknown',
      req.header('user-agent') ?? 'unknown',
    );
    return { data: result, meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Post('logout')
  @HttpCode(200)
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Revoke current device session' })
  async logout(@Req() req: AuthRequest) {
    await this.auth.logout(req.user!.sid, req.user!.sub);
    return { data: { loggedOut: true }, meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Post('logout-all')
  @HttpCode(200)
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Revoke all sessions and devices for current user' })
  async logoutAll(@Req() req: AuthRequest) {
    await this.auth.logoutAll(req.user!.sub);
    return { data: { loggedOutAll: true }, meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Delete('account')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Erase current user account and personal data' })
  async deleteAccount(@Req() req: AuthRequest) {
    const result = await this.auth.deleteAccount(req.user!.sub, req.requestId ?? 'unknown');
    return { data: result, meta: {}, requestId: req.requestId ?? 'unknown' };
  }
}
