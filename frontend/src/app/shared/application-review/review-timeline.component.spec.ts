import { provideTranslateService } from '@ngx-translate/core';
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { type ApplicationReview } from '../../core/models/application-review.model';
import { ReviewTimelineComponent } from './review-timeline.component';

function review(overrides: Partial<ApplicationReview>): ApplicationReview {
  return {
    id: 'r1',
    round: 1,
    decision: 'rejected',
    reason: null,
    correctionFields: [],
    createdAt: '2025-03-01T10:00:00Z',
    ...overrides,
  };
}

describe('ReviewTimelineComponent', () => {
  let fixture: ComponentFixture<ReviewTimelineComponent>;

  function render(reviews: readonly ApplicationReview[]): void {
    fixture = TestBed.createComponent(ReviewTimelineComponent);
    fixture.componentRef.setInput('reviews', reviews);
    fixture.detectChanges();
  }

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [ReviewTimelineComponent],
      providers: [provideTranslateService()],
    }).compileComponents();
  });

  it('shows the empty-state message when there are no reviews', () => {
    render([]);
    expect(fixture.nativeElement.querySelector('.rt-empty')).not.toBeNull();
    expect(fixture.nativeElement.querySelector('.rt-list')).toBeNull();
  });

  it('renders one item per review round with the decision badge', () => {
    render([
      review({ id: 'r1', round: 1, decision: 'rejected' }),
      review({ id: 'r2', round: 2, decision: 'approved' }),
    ]);
    const items = fixture.nativeElement.querySelectorAll('.rt-item');
    expect(items.length).toBe(2);
    const badges = fixture.nativeElement.querySelectorAll('.status-badge');
    expect(badges[0].classList.contains('status-rejected')).toBe(true);
    expect(badges[1].classList.contains('status-approved')).toBe(true);
    expect(items[1].classList.contains('rt-item--ok')).toBe(true);
    expect(items[0].querySelector('time')?.textContent).toContain('2025');
  });

  it('shows the review reason when present and omits the paragraph when absent', () => {
    render([review({ reason: 'ছবিটি অস্পষ্ট' })]);
    expect(fixture.nativeElement.querySelector('.rt-reason')?.textContent?.trim()).toBe(
      'ছবিটি অস্পষ্ট',
    );

    render([review({ reason: null })]);
    expect(fixture.nativeElement.querySelector('.rt-reason')).toBeNull();
  });

  it('lists flagged correction fields with their label keys', () => {
    render([review({ correctionFields: ['personal_info', 'payment'] })]);
    const fields = fixture.nativeElement.querySelectorAll('.rt-fields li');
    expect(fields.length).toBe(2);
    expect(fields[0].textContent?.trim()).toBe('application.fields.personal_info');
    expect(fields[1].textContent?.trim()).toBe('application.fields.payment');
  });

  it('keeps unknown correction-field keys as-is (no label mapping)', () => {
    const component = TestBed.createComponent(ReviewTimelineComponent).componentInstance;
    expect(component.labelKey('mystery_field')).toBe('mystery_field');
    expect(component.labelKey('personal_info')).toBe('application.fields.personal_info');
  });
});
