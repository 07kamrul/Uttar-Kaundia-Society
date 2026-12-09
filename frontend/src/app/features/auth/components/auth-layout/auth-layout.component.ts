import { ChangeDetectionStrategy, Component } from '@angular/core';
import { TranslatePipe } from '@ngx-translate/core';
import { IconComponent, type IconName } from '../../../../shared/icon/icon.component';

interface TrustPoint {
  readonly icon: IconName;
  readonly key: string;
}

const TRUST_POINTS: readonly TrustPoint[] = [
  { icon: 'shield', key: 'auth.brand.secureLogin' },
  { icon: 'lock', key: 'auth.brand.dataSafe' },
  { icon: 'receipt', key: 'auth.brand.duesAnytime' },
];

/**
 * Sign-in frame shared by login / forgot / reset password. Desktop: emerald
 * brand panel with three trust points on the left, the form card (max 440px)
 * on the right. Mobile: the card only, with the logo on top.
 */
@Component({
  selector: 'app-auth-layout',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [TranslatePipe, IconComponent],
  templateUrl: './auth-layout.component.html',
  styleUrl: './auth-layout.component.scss',
})
export class AuthLayoutComponent {
  protected readonly trustPoints = TRUST_POINTS;
}
