import { Controller, Post, Body, HttpException, HttpStatus } from '@nestjs/common';
import { TtsService } from './tts.service';

@Controller('tts')
export class TtsController {
  constructor(private readonly ttsService: TtsService) {}

  @Post()
  async tts(@Body() body: { text: string; languageCode?: string }) {
    console.log('=== TTS REQUEST ===');
    console.log('Text:', body.text);
    console.log('Language:', body.languageCode);
    console.log('API Key exists:', !!process.env.GOOGLETTS_API_KEY);
    console.log('API Key length:', process.env.GOOGLETTS_API_KEY?.length);

    if (!body.text || body.text.trim().length === 0) {
      throw new HttpException('Text is required', HttpStatus.BAD_REQUEST);
    }

    try {
      const audioContent = await this.ttsService.synthesize(
        body.text.trim(),
        body.languageCode || 'en-US'
      );

      console.log('TTS successful, audio length:', audioContent?.length || 0);
      console.log('==================');

      return { audioContent };
    } catch (error) {
      console.error('TTS Controller error:', error.message);
      console.log('==================');
      // Fixed this line - use HttpException, not HttpStatus
      throw new HttpException(error.message, HttpStatus.INTERNAL_SERVER_ERROR);
    }
  }
}
