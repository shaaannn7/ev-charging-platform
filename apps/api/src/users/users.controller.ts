import {
  BadRequestException,
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Patch,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { z } from 'zod';
import { JwtAuthGuard, type AuthRequest } from '../common/guards.js';
import { UsersService } from './users.service.js';

const updateMeSchema = z.object({
  fullName: z.string().min(1).max(120).optional(),
  email: z.string().email().max(180).optional(),
  languageCode: z.enum(['en', 'hi']).optional(),
});

const addVehicleSchema = z.object({
  vehicleId: z.string().uuid(),
  nickname: z.string().max(60).optional(),
  isPrimary: z.boolean().optional(),
});

const updateVehicleSchema = z.object({
  nickname: z.string().max(60).optional(),
  isPrimary: z.boolean().optional(),
});

const uuidSchema = z.string().uuid();

@ApiTags('users')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('users/me')
export class UsersController {
  constructor(private readonly users: UsersService) {}

  @Get()
  @ApiOperation({ summary: 'Get authenticated user profile & preferences' })
  async me(@Req() req: AuthRequest) {
    return { data: await this.users.getMe(req.user!.sub), meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Patch()
  @ApiOperation({ summary: 'Update profile (mass-assignment safe DTO)' })
  async updateMe(@Body() body: unknown, @Req() req: AuthRequest) {
    const parsed = updateMeSchema.safeParse(body);
    if (!parsed.success) throw new BadRequestException({ code: 'VALIDATION_ERROR', message: 'Invalid profile patch.', details: parsed.error.issues });
    return { data: await this.users.updateMe(req.user!.sub, parsed.data), meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Get('export')
  @ApiOperation({ summary: 'Export user personal data (DPDP portability helper)' })
  async exportData(@Req() req: AuthRequest) {
    return { data: await this.users.exportMyData(req.user!.sub), meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Get('sessions')
  @ApiOperation({ summary: 'List active and historical device sessions' })
  async sessions(@Req() req: AuthRequest) {
    return { data: await this.users.listSessions(req.user!.sub), meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Get('vehicles')
  @ApiOperation({ summary: 'List user garage vehicles' })
  async listVehicles(@Req() req: AuthRequest) {
    return { data: await this.users.listUserVehicles(req.user!.sub), meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Post('vehicles')
  @ApiOperation({ summary: 'Add a catalog vehicle to user garage' })
  async addVehicle(@Body() body: unknown, @Req() req: AuthRequest) {
    const parsed = addVehicleSchema.safeParse(body);
    if (!parsed.success) throw new BadRequestException({ code: 'VALIDATION_ERROR', message: 'Invalid garage payload.', details: parsed.error.issues });
    return { data: await this.users.addUserVehicle(req.user!.sub, parsed.data), meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Patch('vehicles/:id')
  @ApiOperation({ summary: 'Update garage vehicle nickname or set as primary' })
  async updateVehicle(@Param('id') id: string, @Body() body: unknown, @Req() req: AuthRequest) {
    if (!uuidSchema.safeParse(id).success) throw new BadRequestException({ code: 'INVALID_ID', message: 'UUID expected.' });
    const parsed = updateVehicleSchema.safeParse(body);
    if (!parsed.success) throw new BadRequestException({ code: 'VALIDATION_ERROR', message: 'Invalid update payload.' });
    return { data: await this.users.updateUserVehicle(req.user!.sub, id, parsed.data), meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Delete('vehicles/:id')
  @ApiOperation({ summary: 'Remove vehicle from garage (auto-promotes next primary)' })
  async deleteVehicle(@Param('id') id: string, @Req() req: AuthRequest) {
    if (!uuidSchema.safeParse(id).success) throw new BadRequestException({ code: 'INVALID_ID', message: 'UUID expected.' });
    return { data: await this.users.deleteUserVehicle(req.user!.sub, id), meta: {}, requestId: req.requestId ?? 'unknown' };
  }
}
