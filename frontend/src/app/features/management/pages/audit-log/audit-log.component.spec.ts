import { TestBed } from '@angular/core/testing';
import { TranslateService, provideTranslateService } from '@ngx-translate/core';
import { of, throwError } from 'rxjs';
import { describe, expect, it, vi } from 'vitest';
import bn from '../../../../../../public/i18n/bn.json';
import type { AuditLogEntry } from '../../../../core/models/admin.model';
import { AdminService } from '../../../../core/services/admin.service';
import { RbacService } from '../../../../core/services/rbac.service';
import { AuditLogComponent } from './audit-log.component';

const ENTRIES: AuditLogEntry[] = [
  {
    id: '1',
    actorAdminId: '7',
    action: 'role.update_permissions',
    entityType: 'role',
    entityId: '2',
    detail: '{"permission_keys":["member.manage"]}',
    createdAt: '2026-10-13T08:00:00Z',
  },
  {
    id: '2',
    actorAdminId: '8',
    action: 'installment_payment.approve',
    entityType: 'installment_payment',
    entityId: '44',
    detail: 'amount=500 trx=BKA9X42P10',
    createdAt: '2026-10-12T08:00:00Z',
  },
  {
    id: '3',
    actorAdminId: null,
    action: 'member.approve',
    entityType: 'member',
    entityId: '9',
    detail: null,
    createdAt: '2026-10-11T08:00:00Z',
  },
];

function setup(list$ = of(ENTRIES)) {
  const listAuditLog = vi.fn(() => list$);
  TestBed.configureTestingModule({
    imports: [AuditLogComponent],
    providers: [
      provideTranslateService(),
      { provide: AdminService, useValue: { listAuditLog } },
      {
        provide: RbacService,
        useValue: {
          listUsers: () =>
            of([
              { id: 7, name: 'Ahsan', email: 'a@x.bd', role: 'super_admin', role_id: 1 },
              { id: 8, name: 'Kamal', email: 'k@x.bd', role: 'administrator', role_id: 3 },
            ]),
        },
      },
    ],
  });
  const t = TestBed.inject(TranslateService);
  t.setTranslation('bn', bn);
  t.use('bn');
  const fixture = TestBed.createComponent(AuditLogComponent);
  fixture.detectChanges();
  const el = fixture.nativeElement as HTMLElement;
  const render = () => fixture.detectChanges();
  const rows = () => [...el.querySelectorAll<HTMLElement>('[data-testid="audit-row"]')];
  return { fixture, el, render, rows, listAuditLog };
}

describe('AuditLogComponent', () => {
  it('renders one row per entry with the resolved admin name', () => {
    const { rows } = setup();
    expect(rows()).toHaveLength(3);
    expect(rows()[0].textContent).toContain('Ahsan');
    expect(rows()[0].textContent).toContain('role.update_permissions');
  });

  it('expands a row to show the free-text detail and collapses it again', () => {
    const { el, render } = setup();
    const toggle = el.querySelector<HTMLButtonElement>(
      '[data-testid="audit-expand"][data-id="2"]',
    )!;
    expect(toggle.getAttribute('aria-expanded')).toBe('false');
    expect(el.querySelector('[data-testid="audit-detail"]')).toBeNull();

    toggle.click();
    render();
    expect(toggle.getAttribute('aria-expanded')).toBe('true');
    expect(el.querySelector('[data-testid="audit-detail"]')?.textContent).toContain(
      'amount=500 trx=BKA9X42P10',
    );

    toggle.click();
    render();
    expect(el.querySelector('[data-testid="audit-detail"]')).toBeNull();
  });

  it('parses JSON detail into key/value pairs', () => {
    const { el, render } = setup();
    el.querySelector<HTMLButtonElement>('[data-testid="audit-expand"][data-id="1"]')!.click();
    render();
    const detail = el.querySelector('[data-testid="audit-detail"]')!;
    expect(detail.querySelector('dt')?.textContent).toContain('permission_keys');
  });

  it('has no expand control when an entry has no detail', () => {
    const { el } = setup();
    expect(el.querySelector('[data-testid="audit-expand"][data-id="3"]')).toBeNull();
  });

  it('filters by free-text search and by action type, and clears filters', () => {
    const { el, render, rows } = setup();
    const search = el.querySelector<HTMLInputElement>('#auditSearch')!;
    search.value = 'bka9x';
    search.dispatchEvent(new Event('input'));
    render();
    expect(rows()).toHaveLength(1);
    expect(rows()[0].textContent).toContain('installment_payment.approve');

    el.querySelector<HTMLButtonElement>('[data-testid="audit-clear"]')!.click();
    render();
    expect(rows()).toHaveLength(3);

    const action = el.querySelector<HTMLSelectElement>('#filterAction')!;
    action.value = 'member.approve';
    action.dispatchEvent(new Event('change'));
    render();
    expect(rows()).toHaveLength(1);
  });

  it('shows an error with retry when the log cannot be loaded', () => {
    const { el, listAuditLog, render } = setup(throwError(() => new Error('x')));
    expect(el.querySelector('[role="alert"]')).not.toBeNull();
    listAuditLog.mockReturnValueOnce(of(ENTRIES));
    el.querySelector<HTMLButtonElement>('[data-testid="audit-retry"]')!.click();
    render();
    expect(el.querySelectorAll('[data-testid="audit-row"]')).toHaveLength(3);
  });

  it('offers no CSV download (no export endpoint exists)', () => {
    const { el } = setup();
    expect(el.textContent).not.toContain('CSV');
  });
});
