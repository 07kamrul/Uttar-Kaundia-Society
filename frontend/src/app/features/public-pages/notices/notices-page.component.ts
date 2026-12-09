import {
  ChangeDetectionStrategy,
  Component,
  DestroyRef,
  computed,
  inject,
  signal,
} from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { RouterLink } from '@angular/router';
import { TranslatePipe } from '@ngx-translate/core';
import { ConfigListService } from '../../../core/services/config-list.service';
import { ContentService } from '../../../core/services/content.service';
import type { ConfigListItem } from '../../../core/models/admin.model';
import type { EventItem, Notice } from '../../../core/models/content.model';
import { SectionLoaderComponent } from '../../../shared/section-loader/section-loader.component';
import { LoadErrorComponent } from '../../../shared/load-error/load-error.component';
import { EmptyStateComponent } from '../../../shared/empty-state/empty-state.component';
import { IconComponent } from '../../../shared/icon/icon.component';
import { BnDatePipe } from '../../../shared/pipes/bn-pipes';
import { ContentTabsComponent } from '../content-tabs/content-tabs.component';
import { UpcomingEventsComponent } from '../upcoming-events/upcoming-events.component';
import { matchesQuery } from '../content-search';

/** Notices shown before "আরও দেখুন"; each tap shows this many more. */
const PAGE_SIZE = 10;

@Component({
  selector: 'app-notices-page',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    SectionLoaderComponent,
    LoadErrorComponent,
    EmptyStateComponent,
    IconComponent,
    RouterLink,
    TranslatePipe,
    BnDatePipe,
    ContentTabsComponent,
    UpcomingEventsComponent,
  ],
  templateUrl: './notices-page.component.html',
  styleUrls: ['../content-page.scss', './notices-page.component.scss'],
})
export class NoticesPageComponent {
  private readonly content = inject(ContentService);
  private readonly configLists = inject(ConfigListService);
  private readonly destroyRef = inject(DestroyRef);

  readonly notices = signal<Notice[]>([]);
  readonly events = signal<EventItem[]>([]);
  readonly categories = signal<ConfigListItem[]>([]);
  readonly loading = signal(true);
  readonly loadError = signal<unknown>(null);
  readonly query = signal('');
  readonly visibleCount = signal(PAGE_SIZE);

  /** Client-side search over the already-loaded list (title + body). */
  readonly filtered = computed(() => {
    const query = this.query();
    return this.notices().filter((row) => matchesQuery(query, row.title, row.body));
  });
  readonly visible = computed(() => this.filtered().slice(0, this.visibleCount()));
  readonly hasMore = computed(() => this.filtered().length > this.visibleCount());

  constructor() {
    this.load();
    this.content
      .listEvents()
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (rows) => this.events.set(rows),
        // The sidebar is supplementary; it simply stays empty on failure.
        error: () => this.events.set([]),
      });
    this.configLists
      .getItems('notice_category')
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (items) => this.categories.set(items),
        // The category chip is optional; the list renders without labels.
        error: () => this.categories.set([]),
      });
  }

  load(): void {
    this.loading.set(true);
    this.loadError.set(null);
    this.content
      .listNotices()
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (rows) => {
          this.notices.set(rows);
          this.loading.set(false);
        },
        error: (err: unknown) => {
          this.loadError.set(err ?? true);
          this.loading.set(false);
        },
      });
  }

  onSearch(value: string): void {
    this.query.set(value);
    this.visibleCount.set(PAGE_SIZE);
  }

  showMore(): void {
    this.visibleCount.update((count) => count + PAGE_SIZE);
  }

  categoryLabel(categoryId: string | null): string {
    if (!categoryId) return '';
    return this.categories().find((item) => item.id === categoryId)?.label ?? '';
  }
}
