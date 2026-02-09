import { Controller, Post, Body } from '@nestjs/common';
import { MeterService } from './meter.service';
import { VehicleService } from './vehicle.service';
import type { MeterTelemetry } from './meter.service';
import type { VehicleTelemetry } from './vehicle.service';

@Controller('v1/ingest')
export class IngestionController {
  constructor(
    private meterService: MeterService,
    private vehicleService: VehicleService,
  ) {}

  @Post('meter')
  async ingestMeter(@Body() data: MeterTelemetry) {
    const meter = await this.meterService.ingestMeterData(data);
    return {
      success: true,
      data: meter,
      message: 'Meter telemetry ingested successfully',
    };
  }

  @Post('vehicle')
  async ingestVehicle(@Body() data: VehicleTelemetry) {
    const vehicle = await this.vehicleService.ingestVehicleData(data);
    return {
      success: true,
      data: vehicle,
      message: 'Vehicle telemetry ingested successfully',
    };
  }
}
