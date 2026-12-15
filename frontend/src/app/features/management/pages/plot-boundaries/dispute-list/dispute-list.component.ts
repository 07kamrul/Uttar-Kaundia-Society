import { ChangeDetectionStrategy, Component, input, output } from '@angular/core';
import { TranslatePipe } from '@ngx-translate/core';
import type { BoundaryDispute } from '../../../../../core/models/plot-boundary.model';
import { IconComponent } from '../../../../../shared/icon/icon.component';
import {
  StatusPillComponent,
  type PillTone,
} from '../../../../../shared/status-pill/status-pill.component';
import { DISPUTE_STATUS_TONES, toneOf } from '../../../../../shared/status-pill/status-tones';
import { formatDigits } from '../plot-boundaries.utils';

export interface DisputeResolveRequest {
  readonly dispute: BoundaryDispute;
  readonly dismiss: boolean;
}

/** Boundary overlap disputes with resolve/dismiss actions (handled by the page). */
@Component({
  selector: 'app-dispute-list',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [TranslatePipe, IconComponent, StatusPillComponent],
  templateUrl: './dispute-list.component.html',
  styleUrl: './dispute-list.component.scss',
})
export class DisputeListComponent {
  readonly disputes = input.required<readonly BoundaryDispute[]>();
  readonly lang = input.required<string>();
  readonly resolve = output<DisputeResolveRequest>();

  protected fmt(value: string | number | null | undefined): string {
    return formatDigits(value, this.lang());
  }

  protected disputeTone(status: string): PillTone {
    return toneOf(DISPUTE_STATUS_TONES, status);
  }
}
