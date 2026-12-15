import { TestBed } from '@angular/core/testing';
import { ActivatedRoute, convertToParamMap, provideRouter, Router } from '@angular/router';
import { provideTranslateService, TranslateService } from '@ngx-translate/core';
import { of, throwError } from 'rxjs';
import { describe, expect, it, vi } from 'vitest';
import bn from '../../../../../../public/i18n/bn.json';
import type { SubmissionSummary } from '../../../../core/models/admin.model';
import { AdminService } from '../../../../core/services/admin.service';
import { FeatureFlagService } from '../../../../core/services/feature-flag.service';
import { SubmissionsListComponent, waitingDays } from './submissions-list.component';

const row = (id: string, needsDag = false): SubmissionSummary => ({
  id,
  fullName: `সদস্য ${id}`,
  mobile: '01711111111',
  status: 'pending',
  createdAt: '2026-01-01T00:00:00Z',
  needsDag,
});

function render(
  options: {
    rows?: SubmissionSummary[];
    fail?: boolean;
    consoleOn?: boolean;
    needsDagOnly?: boolean;
  } = {},
) {
  const listSubmissions = options.fail
    ? vi.fn(() => throwError(() => new Error('boom')))
    : vi.fn(() => of(options.rows ?? [row('1')]));
  TestBed.configureTestingModule({
    imports: [SubmissionsListComponent],
    providers: [
      provideRouter([]),
      provideTranslateService(),
      { provide: AdminService, useValue: { listSubmissions } },
      { provide: FeatureFlagService, useValue: { isEnabled: () => options.consoleOn ?? false } },
      {
        provide: ActivatedRoute,
        useValue: {
          snapshot: {
            queryParamMap: convertToParamMap(options.needsDagOnly ? { needs_dag: '1' } : {}),
          },
          queryParamMap: of(convertToParamMap(options.needsDagOnly ? { needs_dag: '1' } : {})),
        },
      },
    ],
  });
  const translate = TestBed.inject(TranslateService);
  translate.setTranslation('bn', bn);
  translate.use('bn');
  const fixture = TestBed.createComponent(SubmissionsListComponent);
  fixture.detectChanges();
  const el = fixture.nativeElement as HTMLElement;
  return { fixture, el, listSubmissions };
}

describe('SubmissionsListComponent extras', () => {
  it('computes whole waiting days and never goes negative', () => {
    expect(waitingDays('2026-01-08T00:00:00Z', new Date('2026-01-11T00:00:00Z'))).toBe(3);
    expect(waitingDays('2026-01-10T00:00:00Z', new Date('2026-01-11T00:00:00Z'))).toBe(1);
    expect(waitingDays('2999-01-01T00:00:00Z', new Date('2026-01-11T00:00:00Z'))).toBe(0);
    expect(waitingDays('not-a-date', new Date('2026-01-11T00:00:00Z'))).toBe(0);
  });

  it('builds a reference number from the submission year', () => {
    const { fixture } = render({ rows: [row('7')] });
    expect(fixture.componentRef.instance.referenceFor(row('7'))).toBe('REF-2026-0007');
    expect(fixture.componentRef.instance.referenceFor(row('123'))).toBe('REF-2026-0123');
  });

  it('shows the retry error box when the queue fails to load', () => {
    const { fixture, el } = render({ fail: true });
    expect(fixture.componentRef.instance.error()).toBeTruthy();
    expect(el.textContent).toContain('তালিকা লোড করা যায়নি');
  });

  it('keeps only the rows that need a dag under ?needs_dag=1', () => {
    const { fixture, listSubmissions } = render({
      consoleOn: true,
      needsDagOnly: true,
      rows: [row('1', true), row('2', false)],
    });
    expect(fixture.componentRef.instance.submissions().map((s) => s.id)).toEqual(['1']);
    expect(listSubmissions).toHaveBeenCalledWith('pending', undefined);
  });

  it('passes the search term to the queue and reloads', () => {
    const { fixture, listSubmissions } = render({ rows: [row('1')] });
    fixture.componentRef.instance.onSearch('কামরুল');
    expect(listSubmissions).toHaveBeenLastCalledWith('pending', 'কামরুল');
  });

  it('does not reload when the same status chip is picked again', () => {
    const { fixture, listSubmissions } = render({ rows: [row('1')] });
    const before = listSubmissions.mock.calls.length;
    fixture.componentRef.instance.setStatus('pending');
    expect(listSubmissions.mock.calls.length).toBe(before);
    fixture.componentRef.instance.setStatus('');
    expect(fixture.componentRef.instance.statusFilter()).toBe('');
    expect(fixture.componentRef.instance.emptyKey()).toBe('admin.submissionsList.noSubmissions');
  });

  it('opens the submission detail route for a row', async () => {
    const { fixture } = render({ rows: [row('3')] });
    const navigate = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    fixture.componentRef.instance.open(row('3'));
    await fixture.whenStable();
    expect(navigate).toHaveBeenCalledWith(['/submissions', '3']);
  });
});
