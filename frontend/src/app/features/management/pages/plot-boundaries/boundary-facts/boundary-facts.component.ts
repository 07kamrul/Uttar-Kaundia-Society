import { ChangeDetectionStrategy, Component, input } from '@angular/core';
import { TranslatePipe } from '@ngx-translate/core';
import type { AdminBoundary } from '../../../../../core/models/plot-boundary.model';
import { IconComponent } from '../../../../../shared/icon/icon.component';
import { PhoneLinkComponent } from '../../../../../shared/phone/phone-link.component';
import { dagSummary, formatDigits } from '../plot-boundaries.utils';

/** Read-only fact grid for the selected boundary in the review panel. */
@Component({
  selector: 'app-boundary-facts',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [TranslatePipe, IconComponent, PhoneLinkComponent],
  templateUrl: './boundary-facts.component.html',
  styleUrl: './boundary-facts.component.scss',
})
export class BoundaryFactsComponent {
  readonly boundary = input.required<AdminBoundary>();
  readonly lang = input.required<string>();

  protected readonly dagSummary = dagSummary;

  protected fmt(value: string | number | null | undefined): string {
    return formatDigits(value, this.lang());
  }
}
