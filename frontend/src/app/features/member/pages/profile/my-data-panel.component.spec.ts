import { TestBed } from '@angular/core/testing';
import { provideTranslateService, TranslateService } from '@ngx-translate/core';
import { of, throwError } from 'rxjs';
import { describe, expect, it, vi } from 'vitest';
import bn from '../../../../../../public/i18n/bn.json';
import {
  GovernanceService,
  type DataCorrectionRequest,
  type MyDocument,
} from '../../../../core/services/governance.service';
import { MyDataPanelComponent, withExtension } from './my-data-panel.component';

const doc = (overrides: Partial<MyDocument> = {}): MyDocument => ({
  kind: 'nid',
  label: 'APP-0001 NID',
  url: '/files/nid.pdf',
  ...overrides,
});

const request = (overrides: Partial<DataCorrectionRequest> = {}): DataCorrectionRequest => ({
  id: 1,
  member_id: 5,
  field: 'mobile',
  requested_value: '01811111111',
  reason: 'ভুল নম্বর',
  status: 'pending',
  ...overrides,
});

function render(docs: MyDocument[] = [doc()], requests: DataCorrectionRequest[] = [request()]) {
  const myDocuments = vi.fn(() => of({ documents: docs }));
  const myCorrections = vi.fn(() => of(requests));
  const downloadDocument = vi.fn(() => of(new Blob(['x'], { type: 'application/pdf' })));
  const requestCorrection = vi.fn(() => of(request()));
  TestBed.configureTestingModule({
    imports: [MyDataPanelComponent],
    providers: [
      provideTranslateService(),
      {
        provide: GovernanceService,
        useValue: { myDocuments, myCorrections, downloadDocument, requestCorrection },
      },
    ],
  });
  const translate = TestBed.inject(TranslateService);
  translate.setTranslation('bn', bn);
  translate.use('bn');
  const fixture = TestBed.createComponent(MyDataPanelComponent);
  fixture.detectChanges();
  const el = fixture.nativeElement as HTMLElement;
  return { fixture, el, myDocuments, myCorrections, downloadDocument, requestCorrection };
}

describe('withExtension', () => {
  it('appends the extension from the mime type when missing', () => {
    expect(withExtension('receipt', 'application/pdf')).toBe('receipt.pdf');
    expect(withExtension('photo', 'image/jpeg; charset=binary')).toBe('photo.jpg');
    expect(withExtension('pic', 'image/webp')).toBe('pic.webp');
  });

  it('leaves names that already carry the extension alone', () => {
    expect(withExtension('receipt.pdf', 'application/pdf')).toBe('receipt.pdf');
    expect(withExtension('odd', 'application/octet-stream')).toBe('odd');
  });
});

describe('MyDataPanelComponent', () => {
  it('lists the member documents with translated labels', () => {
    const { fixture, el, myDocuments, myCorrections } = render();
    expect(myDocuments).toHaveBeenCalled();
    expect(myCorrections).toHaveBeenCalled();
    expect(fixture.componentRef.instance.documents().length).toBe(1);
    expect(el.textContent).toContain('APP-0001 · জাতীয় পরিচয়পত্র');
    expect(el.textContent).toContain('আমার অনুরোধসমূহ');
    expect(el.textContent).toContain('01811111111');
  });

  it('keeps the label of unknown doc kinds as-is', () => {
    const { fixture } = render([doc({ kind: 'other', label: 'কাস্টম কাগজ' })], []);
    expect(
      fixture.componentRef.instance.docLabel(doc({ kind: 'other', label: 'কাস্টম কাগজ' })),
    ).toBe('কাস্টম কাগজ');
    expect(fixture.componentRef.instance.requests()).toEqual([]);
    expect((fixture.nativeElement as HTMLElement).textContent).toContain(
      'কোনো সংশোধনের অনুরোধ নেই',
    );
  });

  it('downloads a document and names the file after the mime type', () => {
    const anchors: HTMLAnchorElement[] = [];
    const originalCreate = document.createElement.bind(document);
    vi.spyOn(document, 'createElement').mockImplementation((tag: string) => {
      const node = originalCreate(tag);
      if (tag === 'a') {
        const anchor = node as HTMLAnchorElement;
        vi.spyOn(anchor, 'click').mockImplementation(() => {});
        anchors.push(anchor);
      }
      return node;
    });
    const { fixture, downloadDocument } = render();
    fixture.componentRef.instance.download(doc({ label: 'receipt' }));
    expect(downloadDocument).toHaveBeenCalledWith('/files/nid.pdf');
    expect(anchors.map((a) => a.download)).toEqual(['receipt.pdf']);
    expect(fixture.componentRef.instance.downloadError()).toBe('');
    vi.restoreAllMocks();
  });

  it('shows a download error when the stream fails', () => {
    TestBed.configureTestingModule({
      imports: [MyDataPanelComponent],
      providers: [
        provideTranslateService(),
        {
          provide: GovernanceService,
          useValue: {
            myDocuments: () => of({ documents: [] }),
            myCorrections: () => of([]),
            downloadDocument: () => throwError(() => new Error('x')),
          },
        },
      ],
    });
    const translate = TestBed.inject(TranslateService);
    translate.setTranslation('bn', bn);
    translate.use('bn');
    const fixture = TestBed.createComponent(MyDataPanelComponent);
    fixture.detectChanges();
    fixture.componentRef.instance.download(doc());
    fixture.detectChanges();
    expect(fixture.componentRef.instance.downloadError()).toBe('myData.downloadError');
    expect((fixture.nativeElement as HTMLElement).textContent).toContain('ডাউনলোড ব্যর্থ হয়েছে');
  });

  it('files a correction request, clears the form and refreshes the list', () => {
    const { fixture, requestCorrection, myCorrections } = render([], []);
    const c = fixture.componentRef.instance;
    const before = myCorrections.mock.calls.length;
    c.field = 'mobile';
    c.requestedValue = '01811111111';
    c.reason = 'ভুল নম্বর';
    c.submitCorrection();
    expect(requestCorrection).toHaveBeenCalledWith({
      field: 'mobile',
      requested_value: '01811111111',
      reason: 'ভুল নম্বর',
    });
    expect(c.field).toBe('');
    expect(c.requestedValue).toBe('');
    expect(c.reason).toBe('');
    expect(c.submitting()).toBe(false);
    expect(c.submitSuccess()).toBe(true);
    expect(myCorrections.mock.calls.length).toBeGreaterThan(before);
  });

  it('shows the generic save error when the request fails', () => {
    const { fixture, requestCorrection } = render([], []);
    requestCorrection.mockReturnValueOnce(throwError(() => new Error('x')) as never);
    const c = fixture.componentRef.instance;
    c.field = 'name';
    c.requestedValue = 'x';
    c.reason = 'y';
    c.submitCorrection();
    expect(c.submitError()).toBe('common.saveFailed');
    expect(c.submitting()).toBe(false);
    expect(c.submitSuccess()).toBe(false);
  });
});
