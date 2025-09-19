import { Module } from '@nestjs/common';
import { HistoryModule } from './history/history.module';
import { UsersModule } from './users/users.module';

@Module({
  imports: [
    HistoryModule, // Imports all the history feature logic
    UsersModule,   // Imports all the user feature logic
  ],
  exports: [HistoryModule],
})
export class ChatbotModule {}