import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma.service';

export interface VehicleTelemetry {
  vehicleId: string;
  soc: number; // State of Charge (0-100)
  kwhDeliveredDc: number;
  batteryTemp: number;
  timestamp: Date;
}

@Injectable()
export class VehicleService {
  constructor(private prisma: PrismaService) {}

  /**
   * Ingest vehicle telemetry from EV charger and vehicle devices
   * Updates operational store (live) and appends to historical store
   */
  async ingestVehicleData(data: VehicleTelemetry) {
    const { vehicleId, soc, kwhDeliveredDc, batteryTemp, timestamp } = data;

    // Validate input
    if (
      !vehicleId ||
      soc == null ||
      kwhDeliveredDc == null ||
      batteryTemp == null ||
      !timestamp
    ) {
      throw new Error('Invalid vehicle telemetry data');
    }

    // Validate SoC range
    if (soc < 0 || soc > 100) {
      throw new Error('SoC must be between 0 and 100');
    }

    // Use transaction for consistency
    const result = await this.prisma.$transaction([
      // Upsert operational store (hot) - ensures we have the latest state
      this.prisma.vehicle.upsert({
        where: { vehicleId },
        update: {
          soc,
          kwhDeliveredDc,
          batteryTemp,
          timestamp,
        },
        create: {
          vehicleId,
          soc,
          kwhDeliveredDc,
          batteryTemp,
          timestamp,
        },
      }),
      // Append to historical store (cold) - append-only audit trail
      this.prisma.vehicleHistory.create({
        data: {
          vehicleId,
          soc,
          kwhDeliveredDc,
          batteryTemp,
          timestamp,
        },
      }),
    ]);

    return result[0];
  }

  /**
   * Get current vehicle state
   */
  async getVehicleState(vehicleId: string) {
    return this.prisma.vehicle.findUnique({
      where: { vehicleId },
    });
  }

  /**
   * Get vehicle history for a specific time range
   */
  async getVehicleHistory(
    vehicleId: string,
    startTime: Date,
    endTime: Date,
  ) {
    return this.prisma.vehicleHistory.findMany({
      where: {
        vehicleId,
        timestamp: {
          gte: startTime,
          lte: endTime,
        },
      },
      orderBy: {
        timestamp: 'asc',
      },
    });
  }
}
