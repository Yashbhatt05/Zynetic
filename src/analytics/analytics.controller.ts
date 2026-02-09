import { Controller, Get, Param } from '@nestjs/common';
import { AnalyticsService } from './analytics.service';

@Controller('v1/analytics')
export class AnalyticsController {
  constructor(private analyticsService: AnalyticsService) {}

  @Get('performance/:vehicleId')
  async getPerformance(@Param('vehicleId') vehicleId: string) {
    const metrics = await this.analyticsService.getPerformanceMetrics(vehicleId);
    return {
      success: true,
      data: metrics,
    };
  }

  @Get('status/:vehicleId')
  async getVehicleStatus(@Param('vehicleId') vehicleId: string) {
    const status = await this.analyticsService.getVehicleStatus(vehicleId);
    return {
      success: true,
      data: status,
    };
  }

  @Get('alerts/efficiency')
  async getEfficiencyAlerts() {
    const alerts = await this.analyticsService.getEfficiencyAlerts();
    return {
      success: true,
      data: alerts,
      count: alerts.length,
    };
  }
}
