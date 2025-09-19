import { Controller, Get, Post, Body, Param } from '@nestjs/common';
import { HistoryService } from './history.service';
import { CreateHistoryDto } from './dto/create-history.dto';

@Controller('history')
export class HistoryController {
  constructor(private readonly historyService: HistoryService) {}

  @Post() // Handles POST requests to /history
  create(@Body() createHistoryDto: CreateHistoryDto) {
    return this.historyService.create(createHistoryDto);
  }

  @Get(':userId') // Handles GET requests to /history/some-user-id
  findAllForUser(@Param('userId') userId: string) {
    return this.historyService.findAllForUser(userId);
  }
}