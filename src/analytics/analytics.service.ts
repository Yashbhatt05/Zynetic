import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma.service';

export interface PerformanceMetrics {
  vehicleId: string;
  totalEnergyConsumedAc: number;
  totalEnergyDeliveredDc: number;
  efficiencyRatio: number;
  averageBatteryTemp: number;
  sampleCount: number;
  timeRange: {
    startTime: Date;
    endTime: Date;
  };
}

@Injectable()
export class AnalyticsService {
  constructor(private prisma: PrismaService) {}

  /**
   * Get 24-hour performance metrics for a specific vehicle
   * Uses indexed historical data to avoid full table scans
   */
  async getPerformanceMetrics(vehicleId: string): Promise<PerformanceMetrics> {
    // Calculate 24-hour window
    const endTime = new Date();
    const startTime = new Date(endTime.getTime() - 24 * 60 * 60 * 1000);

    // Get vehicle 24-hour history using indexes
    const vehicleHistory = await this.prisma.vehicleHistory.findMany({
      where: {
        vehicleId,
        timestamp: {
          gte: startTime,
          lte: endTime,
        },
      },
      select: { kwhDeliveredDc: true, batteryTemp: true },
      orderBy: { timestamp: 'asc' },
    });

    if (vehicleHistory.length === 0) {
      throw new NotFoundException(
        `No data found for vehicle ${vehicleId} in the last 24 hours`,
      );
    }

    // Get meter history for the same 24-hour window
    // Note: In a real system, we'd join meter data based on charger/meter relationship
    // For this demo, we'll get all meters' data in the window
    const meterHistory = await this.prisma.meterHistory.findMany({
      where: {
        timestamp: {
          gte: startTime,
          lte: endTime,
        },
      },
      select: { kwhConsumedAc: true },
    });

    if (meterHistory.length === 0) {
      throw new NotFoundException(
        `No meter data found for the 24-hour window`,
      );
    }

    // Calculate metrics
    const totalEnergyDeliveredDc = vehicleHistory.reduce(
      (sum, record) => sum + record.kwhDeliveredDc,
      0,
    );

    const totalEnergyConsumedAc = meterHistory.reduce(
      (sum, record) => sum + record.kwhConsumedAc,
      0,
    );

    const averageBatteryTemp =
      vehicleHistory.reduce((sum, record) => sum + record.batteryTemp, 0) /
      vehicleHistory.length;

    const efficiencyRatio =
      totalEnergyConsumedAc > 0
        ? (totalEnergyDeliveredDc / totalEnergyConsumedAc) * 100
        : 0;

    return {
      vehicleId,
      totalEnergyConsumedAc: parseFloat(totalEnergyConsumedAc.toFixed(2)),
      totalEnergyDeliveredDc: parseFloat(totalEnergyDeliveredDc.toFixed(2)),
      efficiencyRatio: parseFloat(efficiencyRatio.toFixed(2)),
      averageBatteryTemp: parseFloat(averageBatteryTemp.toFixed(2)),
      sampleCount: vehicleHistory.length,
      timeRange: {
        startTime,
        endTime,
      },
    };
  }

  /**
   * Get current status of a vehicle (from operational store)
   */
  async getVehicleStatus(vehicleId: string) {
    const vehicle = await this.prisma.vehicle.findUnique({
      where: { vehicleId },
    });

    if (!vehicle) {
      throw new NotFoundException(`Vehicle ${vehicleId} not found`);
    }

    return vehicle;
  }

  /**
   * Get efficiency alerts (vehicles with efficiency below 85%)
   */
  async getEfficiencyAlerts() {
    const vehicles = await this.prisma.vehicle.findMany();
    const alerts: Array<{
      vehicleId: string;
      efficiencyRatio: number;
      status: string;
    }> = [];

    for (const vehicle of vehicles) {
      try {
        const metrics = await this.getPerformanceMetrics(vehicle.vehicleId);
        if (metrics.efficiencyRatio < 85) {
          alerts.push({
            vehicleId: vehicle.vehicleId,
            efficiencyRatio: metrics.efficiencyRatio,
            status: 'ALERT: Low efficiency detected',
          });
        }
      } catch (error) {
        // Skip vehicles with no data
      }
    }

    return alerts;
  }
}
