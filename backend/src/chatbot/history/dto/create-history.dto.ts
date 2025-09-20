// dto/create-history.dto.ts
import { IsString, IsNotEmpty } from 'class-validator';

export class CreateHistoryDto {
  @IsString()
  @IsNotEmpty()
  readonly userId: string;

  @IsString()
  @IsNotEmpty()
  readonly fromLang: string;

  @IsString()
  @IsNotEmpty()
  readonly toLang: string;

  @IsString()
  @IsNotEmpty()
  readonly originalText: string;

  @IsString()
  @IsNotEmpty()
  readonly translatedText: string;
}
