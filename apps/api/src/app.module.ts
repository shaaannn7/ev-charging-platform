import { Module } from '@nestjs/common';
import { InfraModule } from './infra.module.js';
import { HealthController } from './health.controller.js';
import { AuthService } from './auth/auth.service.js';
import { AuthController } from './auth/auth.controller.js';
import { UsersService } from './users/users.service.js';
import { UsersController } from './users/users.controller.js';
import { VehiclesController } from './vehicles/vehicles.controller.js';
import { ChargersService } from './chargers/chargers.service.js';
import { ChargersController, SavedStationsController } from './chargers/chargers.controller.js';
import { CompatibilityController } from './compatibility/compatibility.controller.js';
import { CommunityController, SupportController } from './community/community.controller.js';
import { AdminController } from './admin/admin.controller.js';
import { JwtAuthGuard, OptionalJwtAuthGuard, RolesGuard } from './common/guards.js';

@Module({
  imports: [InfraModule],
  controllers: [
    HealthController,
    AuthController,
    UsersController,
    VehiclesController,
    ChargersController,
    SavedStationsController,
    CompatibilityController,
    CommunityController,
    SupportController,
    AdminController,
  ],
  providers: [
    AuthService,
    UsersService,
    ChargersService,
    JwtAuthGuard,
    OptionalJwtAuthGuard,
    RolesGuard,
  ],
})
export class AppModule {}
