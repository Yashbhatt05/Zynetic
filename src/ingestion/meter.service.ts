import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma.service';

export interface MeterTelemetry {
  meterId: string;
  kwhConsumedAc: number;
  voltage: number;
  timestamp: Date;
}

@Injectable()
export class MeterService {
  constructor(private prisma: PrismaService) {}

  /**
   * Ingest meter telemetry from smart meter devices
   * Updates operational store (live) and appends to historical store
   */
  async ingestMeterData(data: MeterTelemetry) {
    const { meterId, kwhConsumedAc, voltage, timestamp } = data;

    // Validate input
    if (!meterId || kwhConsumedAc == null || voltage == null || !timestamp) {
      throw new Error('Invalid meter telemetry data');
    }

    // Use transaction for consistency
    const result = await this.prisma.$transaction([
      // Upsert operational store (hot) - ensures we have the latest state
      this.prisma.meter.upsert({
        where: { meterId },
        update: {
          kwhConsumedAc,
          voltage,
          timestamp,
        },
        create: {
          meterId,
          kwhConsumedAc,
          voltage,
          timestamp,
        },
      }),
      // Append to historical store (cold) - append-only audit trail
      this.prisma.meterHistory.create({
        data: {
          meterId,
          kwhConsumedAc,
          voltage,
          timestamp,
        },
      }),
    ]);

    return result[0];
  }

  /**
   * Get current meter state
   */
  async getMeterState(meterId: string) {
    return this.prisma.meter.findUnique({
      where: { meterId },
    });
  }

  /**
   * Get meter history for a specific time range
   */
  async getMeterHistory(
    meterId: string,
    startTime: Date,
    endTime: Date,
  ) {
    return this.prisma.meterHistory.findMany({
      where: {
        meterId,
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
