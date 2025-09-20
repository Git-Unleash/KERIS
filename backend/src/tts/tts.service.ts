import { Injectable } from '@nestjs/common';
import { TextToSpeechClient, protos } from '@google-cloud/text-to-speech';
import * as path from 'path';

@Injectable()
export class TtsService {
  private client: TextToSpeechClient;

  constructor() {
    this.client = new TextToSpeechClient({
      keyFilename: path.join(__dirname, '../../keys/google-tts.json'),
    });
  }

  async synthesize(text: string, languageCode: string = 'en-US'): Promise<string> {
    const request: protos.google.cloud.texttospeech.v1.ISynthesizeSpeechRequest = {
      input: { text },
      voice: {
        languageCode,
        ssmlGender: protos.google.cloud.texttospeech.v1.SsmlVoiceGender.NEUTRAL,
      },
      audioConfig: { audioEncoding: protos.google.cloud.texttospeech.v1.AudioEncoding.MP3 },
    };

    const [response] = await this.client.synthesizeSpeech(request);

    if (!response.audioContent) {
      throw new Error('No audio content received from Google TTS');
    }

    if (typeof response.audioContent === 'string') {
      return response.audioContent;
    } else {
      return Buffer.from(response.audioContent).toString('base64');
    }
  }
}
