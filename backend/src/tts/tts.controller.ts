// src/tts/tts.controller.ts
import { Controller, Post, Body, HttpException, HttpStatus } from '@nestjs/common';
import { TtsService } from './tts.service';

@Controller('tts')
export class TtsController {
  constructor(private readonly ttsService: TtsService) {}

  @Post()
  async tts(@Body() body: { text: string; languageCode?: string }) {
    const text = body?.text ?? '';
    const languageCode = body?.languageCode || 'en-US';

    console.log('TTS request body:', { text, languageCode });

    try {
      const audioContent = await this.ttsService.synthesize(text, languageCode);
      console.log('TTS audio content size:', audioContent.length);
      return { audioContent };
    } catch (error: any) {
      console.error('Error in TTS synth:', error?.message ?? error);
      // Return a concise error to the client with a non-200 status
      throw new HttpException(
        { message: error?.message ?? 'TTS failed' },
        HttpStatus.BAD_GATEWAY,
      );
    }
  }
}
