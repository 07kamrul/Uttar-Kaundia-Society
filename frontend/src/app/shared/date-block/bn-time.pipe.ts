import { Pipe, PipeTransform, inject } from '@angular/core';
import { TranslateService } from '@ngx-translate/core';
import type { BnDateInput, BnLang } from '../pipes/bn-format';
import { formatBnTime } from './date-block.component';

/**
 * `{{ iso | bnTime }}` -> `১০:০০ AM` / `10:00 AM`. Impure so it follows the
 * language toggle; memoizes its last result like the bn* pipes.
 */
@Pipe({ name: 'bnTime', pure: false })
export class BnTimePipe implements PipeTransform {
  private readonly translate = inject(TranslateService);
  private last: { input: BnDateInput; lang: BnLang; output: string } | null = null;

  transform(input: BnDateInput): string {
    const lang: BnLang = this.translate.currentLang() === 'en' ? 'en' : 'bn';
    const last = this.last;
    if (last && last.lang === lang && Object.is(last.input, input)) return last.output;
    const output = formatBnTime(input, lang);
    this.last = { input, lang, output };
    return output;
  }
}
