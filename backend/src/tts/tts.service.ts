import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

@Injectable()
export class TtsService {
  constructor(private configService: ConfigService) {}

  async synthesize(text: string, languageCode: string = 'en-US'): Promise<string> {
    const apiKey = this.configService.get<string>('GOOGLETTS_API_KEY') || process.env.GOOGLETTS_API_KEY;
    
    console.log('=== GOOGLE TRANSLATE TTS ===');
    console.log('Text:', text.substring(0, 50) + '...');
    console.log('Language:', languageCode);
    console.log('API Key exists:', !!apiKey);

    if (!apiKey) {
      throw new Error('Google Translate API key not configured');
    }

    // Convert language codes (ml-IN -> ml, hi-IN -> hi)
    const langCode = languageCode.split('-')[0];
    
    // Map some specific cases
    const langMap = {
      'ml': 'ml',   // Malayalam
      'hi': 'hi',   // Hindi  
      'ta': 'ta',   // Tamil
      'te': 'te',   // Telugu
      'kn': 'kn',   // Kannada
      'bn': 'bn',   // Bengali
      'en': 'en',   // English
      'or': 'or',   // Odia
      'as': 'as'    // Assamese
    };

    const targetLang = langMap[langCode] || 'en';

    console.log('Target language:', targetLang);

    try {
      const fetch = (await import('node-fetch')).default;
      
      // Use Google Translate API for TTS
      const url = `https://translate.google.com/translate_tts?ie=UTF-8&q=${encodeURIComponent(text)}&tl=${targetLang}&client=gtx&ttsspeed=0.5`;
      
      console.log('Making request to Google Translate TTS...');
      
      const response = await fetch(url, {
        method: 'GET',
        headers: {
          'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36',
          'Accept': 'audio/mpeg, audio/*',
          'Accept-Language': 'en-US,en;q=0.9',
          'Referer': 'https://translate.google.com/',
          'Connection': 'keep-alive'
        }
      });

      console.log('Google Translate TTS response status:', response.status);
      console.log('Response headers:', Object.fromEntries(response.headers.entries()));

      if (!response.ok) {
        console.error('Google Translate TTS error:', response.status, response.statusText);
        throw new Error(`Google Translate TTS error: ${response.status} ${response.statusText}`);
      }

      const audioBuffer = await response.buffer();
      
      if (audioBuffer.length === 0) {
        throw new Error('Empty audio response from Google Translate TTS');
      }

      const base64Audio = audioBuffer.toString('base64');
      
      console.log('Audio generated successfully');
      console.log('Audio buffer length:', audioBuffer.length);
      console.log('Base64 length:', base64Audio.length);
      console.log('================================');

      return base64Audio;

    } catch (error) {
      console.error('TTS Error:', error.message);
      console.log('================================');
      throw new Error(`TTS synthesis failed: ${error.message}`);
    }
  }
}
