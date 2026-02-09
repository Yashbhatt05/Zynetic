import { Module } from '@nestjs/common';
import { IngestionController } from './ingestion.controller';
import { MeterService } from './meter.service';
import { VehicleService } from './vehicle.service';
import { PrismaService } from '../prisma.service';

@Module({
  controllers: [IngestionController],
  providers: [MeterService, VehicleService, PrismaService],
  exports: [MeterService, VehicleService],
})
export class IngestionModule {}
