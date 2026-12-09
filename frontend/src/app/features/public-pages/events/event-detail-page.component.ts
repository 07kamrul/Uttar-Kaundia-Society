import {
  ChangeDetectionStrategy,
  Component,
  DestroyRef,
  computed,
  inject,
  signal,
} from '@angular/core';
import { takeUntilDestroyed, toSignal } from '@angular/core/rxjs-interop';
import { ActivatedRoute, RouterLink } from '@angular/router';
import { map } from 'rxjs';
import { TranslatePipe } from '@ngx-translate/core';
import { ConfigListService } from '../../../core/services/config-list.service';
import { ContentService } from '../../../core/services/content.service';
import type { ConfigListItem } from '../../../core/models/admin.model';
import type { EventItem } from '../../../core/models/content.model';
import { SectionLoaderComponent } from '../../../shared/section-loader/section-loader.component';
import { EmptyStateComponent } from '../../../shared/empty-state/empty-state.component';
import { DateBlockComponent } from '../../../shared/date-block/date-block.component';
import { BnTimePipe } from '../../../shared/date-block/bn-time.pipe';
import { IconComponent } from '../../../shared/icon/icon.component';
import { BnDatePipe } from '../../../shared/pipes/bn-pipes';

@Component({
  selector: 'app-event-detail-page',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    SectionLoaderComponent,
    EmptyStateComponent,
    DateBlockComponent,
    IconComponent,
    RouterLink,
    TranslatePipe,
    BnDatePipe,
    BnTimePipe,
  ],
  templateUrl: './event-detail-page.component.html',
  styleUrls: ['../content-page.scss', './event-detail-page.component.scss'],
})
export class EventDetailPageComponent {
  private readonly content = inject(ContentService);
  private readonly configLists = inject(ConfigListService);
  private readonly route = inject(ActivatedRoute);
  private readonly destroyRef = inject(DestroyRef);

  /** The route id; the component is reused when only `:id` changes. */
  private readonly id = toSignal(this.route.paramMap.pipe(map((params) => params.get('id'))), {
    initialValue: null,
  });
  /** The events feed; `null` until it has loaded. */
  private readonly rows = signal<EventItem[] | null>(null);
  private readonly loadFailed = signal(false);

  readonly categories = signal<ConfigListItem[]>([]);
  readonly event = computed(() => this.rows()?.find((row) => row.id === this.id()) ?? null);
  readonly loading = computed(() => this.rows() === null && !this.loadFailed());
  readonly notFound = computed(
    () => this.loadFailed() || (this.rows() !== null && this.event() === null),
  );

  readonly categoryLabel = computed(() => {
    const categoryId = this.event()?.categoryId;
    if (!categoryId) return '';
    return this.categories().find((item) => item.id === categoryId)?.label ?? '';
  });

  readonly isPast = computed(() => {
    const event = this.event();
    return event !== null && new Date(event.startAt).getTime() < Date.now();
  });

  constructor() {
    // Same list endpoint as the events page - there is no single-row public
    // read, so the detail view picks its row out of the feed.
    this.content
      .listEvents()
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (rows) => this.rows.set(rows),
        error: () => this.loadFailed.set(true),
      });

    this.configLists
      .getItems('event_category')
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (items) => this.categories.set(items),
        // The category chip is optional.
        error: () => this.categories.set([]),
      });
  }
}
