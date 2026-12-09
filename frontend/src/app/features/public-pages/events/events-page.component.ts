import {
  ChangeDetectionStrategy,
  ChangeDetectorRef,
  Component,
  DestroyRef,
  OnInit,
  inject,
} from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { RouterLink } from '@angular/router';
import { TranslatePipe, TranslateService } from '@ngx-translate/core';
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
import { ContentTabsComponent } from '../content-tabs/content-tabs.component';

@Component({
  selector: 'app-events-page',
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
    ContentTabsComponent,
  ],
  templateUrl: './events-page.component.html',
  styleUrls: ['../content-page.scss', './events-page.component.scss'],
})
export class EventsPageComponent implements OnInit {
  upcoming: EventItem[] = [];
  past: EventItem[] = [];
  categories: ConfigListItem[] = [];
  loading = true;
  error = '';

  private readonly content = inject(ContentService);
  private readonly configLists = inject(ConfigListService);
  private readonly cdr = inject(ChangeDetectorRef);
  private readonly translate = inject(TranslateService);
  private readonly destroyRef = inject(DestroyRef);

  ngOnInit(): void {
    this.load();

    this.configLists
      .getItems('event_category')
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (items) => {
          this.categories = items;
          this.cdr.markForCheck();
        },
        error: () => {
          // The category chip is optional.
        },
      });
  }

  load(): void {
    this.loading = true;
    this.error = '';
    this.content
      .listEvents()
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (rows) => {
          // The endpoint returns upcoming rows first, so a single pass over the
          // response keeps both sections in the server's order.
          const now = Date.now();
          this.upcoming = rows.filter((row) => new Date(row.startAt).getTime() >= now);
          this.past = rows.filter((row) => new Date(row.startAt).getTime() < now);
          this.loading = false;
          this.cdr.markForCheck();
        },
        error: () => {
          this.error = this.translate.instant('events.errors.loadFailed');
          this.loading = false;
          this.cdr.markForCheck();
        },
      });
  }

  categoryLabel(categoryId: string | null): string {
    if (!categoryId) return '';
    return this.categories.find((item) => item.id === categoryId)?.label ?? '';
  }
}
