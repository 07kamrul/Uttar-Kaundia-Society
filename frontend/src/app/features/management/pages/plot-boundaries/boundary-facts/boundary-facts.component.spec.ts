import { provideTranslateService } from '@ngx-translate/core';
import { ComponentFixture, TestBed } from '@angular/core/testing';
import type { AdminBoundary } from '../../../../../core/models/plot-boundary.model';
import { BoundaryFactsComponent } from './boundary-facts.component';

const BOUNDARY: AdminBoundary = {
  id: 11,
  propertyId: 3,
  status: 'pending',
  geometry: {
    type: 'Polygon',
    coordinates: [
      [
        [0, 0],
        [1, 0],
        [1, 1],
        [0, 0],
      ],
    ],
  },
  computedAreaSqm: 1234,
  computedAreaShotangsho: 30,
  currentVersion: 2,
  liveVersionId: null,
  pendingVersionId: 22,
  liveReviewStatus: null,
  pendingReviewStatus: 'pending',
  isDisputed: false,
  reviewNote: null,
  isDeleted: false,
  deletedReason: null,
  deletedAt: null,
  rsDag: '456',
  csDag: null,
  landQuantity: '10',
  khatianNo: '1234',
  memberName: 'রহিম উদ্দিন',
  memberMobile: '01712345678',
  rsPlotNo: '789',
  rsMatchPct: 85,
};

describe('BoundaryFactsComponent', () => {
  let fixture: ComponentFixture<BoundaryFactsComponent>;

  function render(boundary: Partial<AdminBoundary> = {}, lang = 'bn'): void {
    fixture = TestBed.createComponent(BoundaryFactsComponent);
    fixture.componentRef.setInput('boundary', { ...BOUNDARY, ...boundary });
    fixture.componentRef.setInput('lang', lang);
    fixture.detectChanges();
  }

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [BoundaryFactsComponent],
      providers: [provideTranslateService()],
    }).compileComponents();
  });

  it('renders the member name and a tappable phone link', () => {
    render();
    const text = fixture.nativeElement.textContent;
    expect(text).toContain('রহিম উদ্দিন');
    expect(fixture.nativeElement.querySelector('.phone-link')).not.toBeNull();
  });

  it('localizes digits in the bn locale', () => {
    render({}, 'bn');
    const text = fixture.nativeElement.textContent;
    expect(text).toContain('১২৩৪'); // khatianNo
    expect(text).toContain('#৩'); // propertyId
    expect(text).toContain('১২৩৪ m²'); // computedAreaSqm
    expect(text).toContain('৩০'); // computedAreaShotangsho
  });

  it('keeps ASCII digits in the en locale', () => {
    render({}, 'en');
    expect(fixture.nativeElement.textContent).toContain('1234');
    expect(fixture.nativeElement.textContent).not.toContain('১২৩৪');
  });

  it('shows an em dash for missing values', () => {
    render({ khatianNo: null, landQuantity: null, rsPlotNo: null, rsMatchPct: null });
    const text = fixture.nativeElement.textContent;
    expect(text).toContain('—');
    // No RS match -> placeholder branch instead of the match value.
    expect(text).not.toContain('789');
  });

  it('summarises RS and CS dag numbers, joining the present ones', () => {
    render();
    expect(fixture.nativeElement.textContent).toContain('RS 456');
    expect(fixture.nativeElement.textContent).not.toContain('CS');

    render({ rsDag: null, csDag: '12' });
    expect(fixture.nativeElement.textContent).toContain('CS 12');
  });
});
