export class CreateHistoryDto {
  readonly userId: string;
  readonly fromLang: string;
  readonly toLang: string;
  readonly originalText: string;
  readonly translatedText: string;
}