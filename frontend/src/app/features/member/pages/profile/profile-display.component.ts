import { ChangeDetectionStrategy, Component, inject } from '@angular/core';
import { Router, RouterLink } from '@angular/router';
import { TranslatePipe } from '@ngx-translate/core';
import { AuthService } from '../../../../core/services/auth.service';
import { DataSaverService } from '../../../../core/services/data-saver.service';
import { FeatureFlagService } from '../../../../core/services/feature-flag.service';
import { LanguageService, type LanguageCode } from '../../../../core/services/language.service';
import { TextSizeService, type TextSize } from '../../../../core/services/text-size.service';
import { ThemeService } from '../../../../core/services/theme.service';
import { IconComponent } from '../../../../shared/icon/icon.component';
import { PROFILE_TILES, isNavItemVisible } from '../../../shell/nav-areas';

interface Choice<T> {
  value: T;
  labelKey: string;
}

const THEME_CHOICES: readonly Choice<'light' | 'dark'>[] = [
  { value: 'light', labelKey: 'nav.lightTheme' },
  { value: 'dark', labelKey: 'nav.darkTheme' },
];
const TEXT_SIZE_CHOICES: readonly Choice<TextSize>[] = [
  { value: 'sm', labelKey: 'profile.display.textSizeSm' },
  { value: 'md', labelKey: 'profile.display.textSizeMd' },
  { value: 'lg', labelKey: 'profile.display.textSizeLg' },
];
const LANGUAGE_CHOICES: readonly Choice<LanguageCode>[] = [
  { value: 'bn', labelKey: 'lang.bn' },
  { value: 'en', labelKey: 'lang.en' },
];
const MEMBERSHIP_ROUTE = '/membership';

/** nav_five_areas: the profile page's "প্রদর্শন" (theme, text size, data saver,
 * language), "আমার সদস্যপদ" and "নিরাপত্তা" (password, log out) cards. */
@Component({
  selector: 'app-profile-display',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [RouterLink, TranslatePipe, IconComponent],
  templateUrl: './profile-display.component.html',
  styleUrl: './profile-display.component.scss',
})
export class ProfileDisplayComponent {
  readonly theme = inject(ThemeService);
  readonly textSize = inject(TextSizeService);
  readonly dataSaver = inject(DataSaverService);
  readonly language = inject(LanguageService);
  private readonly flags = inject(FeatureFlagService);
  private readonly auth = inject(AuthService);
  private readonly router = inject(Router);

  readonly themeChoices = THEME_CHOICES;
  readonly textSizeChoices = TEXT_SIZE_CHOICES;
  readonly languageChoices = LANGUAGE_CHOICES;

  /** ui_a11y_v2: the ছোট / মাঝারি / বড় text size. */
  get a11yOn(): boolean {
    return this.flags.isEnabled('ui_a11y_v2');
  }
  /** data_saver: "ডেটা সাশ্রয়" switch (preloading, tile gate, tap-to-load). */
  get dataSaverOn(): boolean {
    return this.flags.isEnabled('data_saver');
  }

  private readonly links = PROFILE_TILES.filter((t) =>
    isNavItemVisible(t, this.auth.role, (keys) => this.auth.hasAnyPermission(keys)),
  );
  readonly membershipLinks = this.links.filter((t) => t.route === MEMBERSHIP_ROUTE);
  readonly securityLinks = this.links.filter((t) => t.route !== MEMBERSHIP_ROUTE);

  chooseTheme(mode: 'light' | 'dark'): void {
    if (this.theme.theme() !== mode) this.theme.toggle();
  }

  chooseLanguage(code: LanguageCode): void {
    if (this.language.lang() !== code) this.language.setLang(code);
  }

  logout(): void {
    this.auth.logout();
    this.router.navigate(['/login']);
  }
}
