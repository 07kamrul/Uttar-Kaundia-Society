import {
  ChangeDetectionStrategy,
  Component,
  DestroyRef,
  PendingTasks,
  computed,
  inject,
  signal,
} from '@angular/core';
import { takeUntilDestroyed, toSignal } from '@angular/core/rxjs-interop';
import { ActivatedRoute, RouterLink } from '@angular/router';
import { TranslatePipe } from '@ngx-translate/core';
import { map } from 'rxjs';
import { ConfigListService } from '../../../core/services/config-list.service';
import { ContentService } from '../../../core/services/content.service';
import type { ConfigListItem } from '../../../core/models/admin.model';
import type { Notice } from '../../../core/models/content.model';
import { SectionLoaderComponent } from '../../../shared/section-loader/section-loader.component';
import { LoadErrorComponent } from '../../../shared/load-error/load-error.component';
import { EmptyStateComponent } from '../../../shared/empty-state/empty-state.component';
import { IconComponent } from '../../../shared/icon/icon.component';
import { BnDatePipe } from '../../../shared/pipes/bn-pipes';
import { copyText } from '../../../shared/phone/copy-text';

/** Compact cards under "আরও নোটিশ". */
const MORE_LIMIT = 3;

type CopyState = 'copied' | 'failed' | null;

@Component({
  selector: 'app-notice-detail-page',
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
  ],
  templateUrl: './notice-detail-page.component.html',
  styleUrls: ['../content-page.scss', './notice-detail-page.component.scss'],
})
export class NoticeDetailPageComponent {
  private readonly content = inject(ContentService);
  private readonly configLists = inject(ConfigListService);
  private readonly route = inject(ActivatedRoute);
  private readonly destroyRef = inject(DestroyRef);
  private readonly pendingTasks = inject(PendingTasks);

  /** The route id; the component is reused when "আরও নোটিশ" links to a sibling. */
  private readonly id = toSignal(this.route.paramMap.pipe(map((params) => params.get('id'))), {
    initialValue: null,
  });

  readonly rows = signal<Notice[]>([]);
  readonly categories = signal<ConfigListItem[]>([]);
  readonly loading = signal(true);
  readonly loadError = signal<unknown>(null);
  readonly copyState = signal<CopyState>(null);

  readonly notice = computed(() => this.rows().find((row) => row.id === this.id()) ?? null);
  readonly more = computed(() =>
    this.rows()
      .filter((row) => row.id !== this.id())
      .slice(0, MORE_LIMIT),
  );
  readonly categoryLabel = computed(() => {
    const categoryId = this.notice()?.categoryId;
    if (!categoryId) return '';
    return this.categories().find((item) => item.id === categoryId)?.label ?? '';
  });

  constructor() {
    this.load();
    this.configLists
      .getItems('notice_category')
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (items) => this.categories.set(items),
        // The category chip is optional.
        error: () => this.categories.set([]),
      });
  }

  /** No single-row public endpoint: the detail view reads the list and picks its row. */
  load(): void {
    this.loading.set(true);
    this.loadError.set(null);
    this.content
      .listNotices()
      .pipe(takeUntilDestroyed(this.destroyRef))
      .subscribe({
        next: (rows) => {
          this.rows.set(rows);
          this.loading.set(false);
        },
        error: (err: unknown) => {
          this.loadError.set(err ?? true);
          this.loading.set(false);
        },
      });
  }

  copyLink(): void {
    this.copyState.set(null);
    void this.pendingTasks.run(async () => {
      try {
        await copyText(window.location.href);
        this.copyState.set('copied');
      } catch {
        this.copyState.set('failed');
      }
    });
  }
}
