import type {
  AdminInstallmentPayment,
  PaymentStatus,
} from '../../../../core/services/installment-payment.service';
import type {
  AdminOtherFeePayment,
  OtherFeeKind,
} from '../../../../core/services/other-fee-verification.service';
import type { AdminCostSharePayment } from '../../../../core/services/cost-share-payment.service';
import { monthNameKey } from '../../../../shared/constants/months';

export type VerificationKind = 'installment' | 'cost_share' | 'other_fee';

/** One thing the member is paying for (a month, a cost share, a fee). */
export interface VerificationItem {
  label: string;
  amount: number | null;
}

/** One queue entry, whichever kind it came from. */
export interface VerificationRow {
  kind: VerificationKind;
  id: number;
  /** other_fee only: which table the id belongs to (fee and picnic ids overlap). */
  feeKind?: OtherFeeKind;
  memberName: string | null;
  memberDisplayId: string | null;
  headline: string;
  items: readonly VerificationItem[];
  amount: number;
  /** Cost shares only: what is still unpaid on the share (before pending payments). */
  remaining: number | null;
  method: string;
  transactionRef: string;
  /** Masked society account the member says they paid into (bank/MFS only). */
  accountSnapshot: string | null;
  paidOn: string;
  /** When the member submitted it; other fees do not report it. */
  submittedAt: string | null;
  senderAccount: string | null;
  note: string | null;
  rejectionReason: string | null;
  proofUrl: string | null;
  status: PaymentStatus;
}

/** Method keys offered as filter chips, in the order the spec lists them. */
export const METHOD_FILTERS = ['bkash', 'nagad', 'rocket', 'bank', 'cash'] as const;
export type MethodFilter = (typeof METHOD_FILTERS)[number];

const KNOWN_METHODS: readonly string[] = [...METHOD_FILTERS, 'other'];

/** i18n key for a stored method value, or null when the value is not a known key. */
export function methodLabelKey(method: string): string | null {
  const key = method.trim().toLowerCase();
  return KNOWN_METHODS.includes(key) ? `admin.paymentVerifications.methods.${key}` : null;
}

const IMAGE_EXT = /\.(png|jpe?g|gif|webp|bmp|avif)(\?.*)?$/i;

/** Only image proofs get the inline viewer; PDFs and others open in a new tab. */
export function isImageProof(url: string | null): boolean {
  return !!url && IMAGE_EXT.test(url);
}

/** Case-insensitive match on member name, member ID or TrxID. */
export function matchesSearch(row: VerificationRow, term: string): boolean {
  const needle = term.trim().toLowerCase();
  if (!needle) return true;
  return [row.memberName, row.memberDisplayId, row.transactionRef].some((v) =>
    (v ?? '').toLowerCase().includes(needle),
  );
}

type Translate = (key: string) => string;

export function fromInstallment(p: AdminInstallmentPayment, t: Translate): VerificationRow {
  const items = p.installments.map((i) => ({
    label: `${t(monthNameKey(i.month))} ${i.year}`,
    amount: i.amount,
  }));
  return {
    kind: 'installment',
    id: p.id,
    memberName: p.memberName,
    memberDisplayId: p.memberDisplayId,
    headline: items.map((i) => i.label).join(', '),
    items,
    amount: p.amount,
    remaining: null,
    method: p.method,
    transactionRef: p.transactionRef,
    accountSnapshot: p.paymentAccountSnapshot,
    paidOn: p.paidOn,
    submittedAt: p.createdAt,
    senderAccount: p.senderAccount,
    note: p.note,
    rejectionReason: p.rejectionReason,
    proofUrl: p.proofUrl,
    status: p.status,
  };
}

export function fromShare(p: AdminCostSharePayment, t: Translate): VerificationRow {
  const headline = p.costTitle ?? t('admin.paymentVerifications.costTitle');
  return {
    kind: 'cost_share',
    id: p.id,
    memberName: p.memberName,
    memberDisplayId: p.memberDisplayId,
    headline,
    items: [{ label: headline, amount: p.amount }],
    amount: p.amount,
    remaining: p.remaining,
    method: p.method,
    transactionRef: p.transactionRef,
    accountSnapshot: null,
    paidOn: p.paidOn,
    submittedAt: p.createdAt,
    senderAccount: p.senderAccount,
    note: p.note,
    rejectionReason: p.rejectionReason,
    proofUrl: p.proofUrl,
    status: p.status,
  };
}

export function fromOtherFee(p: AdminOtherFeePayment): VerificationRow {
  return {
    kind: 'other_fee',
    feeKind: p.kind,
    id: p.id,
    memberName: p.memberName,
    memberDisplayId: p.memberDisplayId,
    headline: p.feeLabel,
    items: [{ label: p.feeLabel, amount: p.amount }],
    amount: p.amount,
    remaining: null,
    method: p.method ?? '',
    transactionRef: p.receiptNo ?? '',
    accountSnapshot: p.paymentAccountSnapshot,
    paidOn: p.paymentDate,
    submittedAt: null,
    senderAccount: null,
    note: null,
    rejectionReason: p.rejectionReason,
    proofUrl: p.proofUrl,
    status: p.status,
  };
}
