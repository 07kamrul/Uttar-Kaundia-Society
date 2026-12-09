import { ChangeDetectionStrategy, Component, computed, input, output } from '@angular/core';
import { TranslatePipe } from '@ngx-translate/core';
import type { FinanceOverview, FinanceStatus } from '../../../../../core/services/finance.service';
import type { ArrearItem } from '../../../../../core/services/governance.service';
import { IconComponent, type IconName } from '../../../../../shared/icon/icon.component';
import { BnDatePipe, BnNumberPipe, TakaPipe } from '../../../../../shared/pipes/bn-pipes';

/** How many members the "highest dues" card lists. */
const TOP_DUES_LIMIT = 5;

type KpiKey = 'monthIncome' | 'monthExpense' | 'monthNet' | 'balance';

interface KpiCard {
  readonly key: KpiKey;
  readonly labelKey: string;
  readonly icon: IconName;
  readonly value: number;
  readonly isNegative: boolean;
}

const STATUS_CLASS: Record<FinanceStatus, string> = {
  approved: 'status-approved',
  pending: 'status-pending',
  rejected: 'status-rejected',
  draft: '',
};

/** Presentational finance overview (stitch ._25): month KPIs, pending, recent, top dues. */
@Component({
  selector: 'app-finance-overview',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [TranslatePipe, IconComponent, BnDatePipe, BnNumberPipe, TakaPipe],
  templateUrl: './finance-overview.component.html',
  styleUrl: './finance-overview.component.scss',
})
export class FinanceOverviewComponent {
  readonly overview = input.required<FinanceOverview>();
  /** Members' arrears (`member.view_all`); null hides the card. */
  readonly arrears = input<readonly ArrearItem[] | null>(null);
  readonly showPending = output<void>();

  readonly kpis = computed<KpiCard[]>(() => {
    const o = this.overview();
    const card = (key: KpiKey, icon: IconName, value: number): KpiCard => ({
      key,
      labelKey: `admin.financeManagement.overview.${key}`,
      icon,
      value,
      isNegative: value < 0,
    });
    return [
      card('monthIncome', 'coin', o.monthIncome),
      card('monthExpense', 'receipt', o.monthExpense),
      card('monthNet', 'chart', o.monthNet),
      card('balance', 'wallet', o.balance),
    ];
  });

  readonly topDues = computed<ArrearItem[] | null>(() => {
    const items = this.arrears();
    if (!items) return null;
    return items
      .filter((a) => a.in_arrears && a.arrears_amount > 0)
      .sort((a, b) => b.arrears_amount - a.arrears_amount)
      .slice(0, TOP_DUES_LIMIT);
  });

  statusClass(status: FinanceStatus): string {
    return STATUS_CLASS[status];
  }
}
