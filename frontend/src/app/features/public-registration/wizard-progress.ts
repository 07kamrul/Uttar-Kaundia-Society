/** Where a wizard step stands relative to the step the member is on. */
export type StepState = 'done' | 'current' | 'upcoming';

const FULL_PERCENT = 100;

export function stepState(stepId: number, currentStep: number): StepState {
  if (stepId < currentStep) return 'done';
  return stepId === currentStep ? 'current' : 'upcoming';
}

/** Width of the compact progress bar: the share of steps reached, 0..100. */
export function progressPercent(currentStep: number, totalSteps: number): number {
  if (totalSteps <= 0) return 0;
  const clamped = Math.min(Math.max(currentStep, 0), totalSteps);
  return Math.round((clamped / totalSteps) * FULL_PERCENT);
}
