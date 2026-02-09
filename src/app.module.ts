import { Module } from '@nestjs/common';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { IngestionModule } from './ingestion/ingestion.module';
import { AnalyticsModule } from './analytics/analytics.module';
import { PrismaService } from './prisma.service';

@Module({
  imports: [IngestionModule, AnalyticsModule],
  controllers: [AppController],
  providers: [AppService, PrismaService],
})
export class AppModule {}
