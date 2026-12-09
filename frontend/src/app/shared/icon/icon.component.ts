import { ChangeDetectionStrategy, Component, Input, inject } from '@angular/core';
import { DomSanitizer, type SafeHtml } from '@angular/platform-browser';

export type IconName =
  | 'dashboard'
  | 'user'
  | 'wallet'
  | 'lock'
  | 'inbox'
  | 'users'
  | 'logout'
  | 'menu'
  | 'close'
  | 'chevron-right'
  | 'chevron-left'
  | 'sun'
  | 'moon'
  | 'trash'
  | 'check'
  | 'x'
  | 'sparkle'
  | 'shield'
  | 'doc'
  | 'coin'
  | 'arrowleft'
  | 'eye'
  | 'eye-off'
  | 'phone'
  | 'mail'
  | 'map'
  | 'pin'
  | 'copy'
  | 'download'
  | 'alert'
  | 'chevron-down'
  | 'search'
  | 'check-circle'
  | 'more-vertical'
  | 'key'
  | 'edit'
  | 'plus'
  | 'id-card'
  | 'receipt'
  | 'chart'
  | 'layers'
  | 'whatsapp'
  | 'refresh'
  | 'rotate'
  | 'zoom-in'
  | 'zoom-out'
  | 'external'
  | 'clock'
  | 'filter'
  | 'history';

const ICON_PATHS: Record<IconName, string> = {
  dashboard:
    '<rect x="3" y="3" width="7" height="9" rx="1.5"/><rect x="14" y="3" width="7" height="5" rx="1.5"/><rect x="14" y="12" width="7" height="9" rx="1.5"/><rect x="3" y="16" width="7" height="5" rx="1.5"/>',
  user: '<circle cx="12" cy="8" r="3.5"/><path d="M5 20c0-3.87 3.13-7 7-7s7 3.13 7 7"/>',
  wallet:
    '<rect x="3" y="6" width="18" height="13" rx="2"/><path d="M3 10h18"/><circle cx="16.5" cy="14.5" r="1.25"/>',
  lock: '<rect x="4.5" y="10.5" width="15" height="10" rx="2"/><path d="M8 10.5V7a4 4 0 0 1 8 0v3.5"/>',
  inbox:
    '<path d="M3 12h4.5l1.5 3h6l1.5-3H21"/><path d="M5 5h14l2 7v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-6z"/>',
  users:
    '<circle cx="9" cy="8" r="3"/><path d="M2.5 20c0-3.31 2.91-6 6.5-6s6.5 2.69 6.5 6"/><circle cx="17.5" cy="8.5" r="2.25"/><path d="M15.5 14.2c2.9.4 5 2.7 5 5.8"/>',
  logout:
    '<path d="M15 4h3a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2h-3"/><path d="M10 8l-4 4 4 4"/><path d="M6 12h12"/>',
  menu: '<path d="M4 6h16"/><path d="M4 12h16"/><path d="M4 18h16"/>',
  close: '<path d="M6 6l12 12"/><path d="M18 6L6 18"/>',
  'chevron-right': '<path d="M9 6l6 6-6 6"/>',
  'chevron-left': '<path d="M15 6l-6 6 6 6"/>',
  sun: '<circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.2 4.2l1.4 1.4M18.4 18.4l1.4 1.4M2 12h2M20 12h2M4.2 19.8l1.4-1.4M18.4 5.6l1.4-1.4"/>',
  moon: '<path d="M21 12.8A9 9 0 1 1 11.2 3 7 7 0 0 0 21 12.8Z"/>',
  trash: '<path d="M3 6h18"/><path d="M8 6V4h8v2"/><path d="M6 6l1 15h10l1-15"/>',
  check: '<path d="M20 6 9 17l-5-5"/>',
  x: '<path d="M18 6 6 18"/><path d="M6 6l12 12"/>',
  sparkle:
    '<path d="M12 2l1.8 5.4L19 9l-5.2 1.6L12 16l-1.8-5.4L5 9l5.2-1.6z"/><path d="M19 15l.8 2.2L22 18l-2.2.8L19 21l-.8-2.2L16 18l2.2-.8z"/>',
  shield: '<path d="M12 3l7 3v5c0 4.5-3 8-7 10-4-2-7-5.5-7-10V6z"/>',
  doc: '<path d="M7 3h7l4 4v14H7z"/><path d="M14 3v4h4"/><path d="M9.5 12h5M9.5 15.5h5"/>',
  coin: '<circle cx="12" cy="12" r="8.5"/><path d="M9.5 15.5V9.8c0-1 .8-1.8 1.8-1.8h.4c1 0 1.8.8 1.8 1.8v.2M9.5 12.3h4.5"/>',
  arrowleft: '<path d="M19 12H5"/><path d="M11 6l-6 6 6 6"/>',
  eye: '<path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7-10-7-10-7z"/><circle cx="12" cy="12" r="3"/>',
  'eye-off':
    '<path d="M3 3l18 18"/><path d="M10.6 5.2A10.4 10.4 0 0 1 12 5c6.5 0 10 7 10 7a17.9 17.9 0 0 1-3.6 4.5"/><path d="M6.6 6.7C3.9 8.5 2 12 2 12s3.5 7 10 7a10 10 0 0 0 4.4-1"/><path d="M9.9 9.9a3 3 0 0 0 4.2 4.2"/>',
  phone:
    '<path d="M6.5 3h3l1.5 4.5-2 1.5a12.5 12.5 0 0 0 6 6l1.5-2L21 14.5v3A2.5 2.5 0 0 1 18.5 20 15.5 15.5 0 0 1 4 5.5 2.5 2.5 0 0 1 6.5 3z"/>',
  map: '<path d="M3 6.5 9 4l6 2.5L21 4v13.5L15 20l-6-2.5L3 20z"/><path d="M9 4v13.5M15 6.5V20"/>',
  pin: '<path d="M12 21s-6.5-5.2-6.5-10.5a6.5 6.5 0 1 1 13 0C18.5 15.8 12 21 12 21z"/><circle cx="12" cy="10.5" r="2.5"/>',
  copy: '<rect x="9" y="9" width="11" height="11" rx="2"/><path d="M5 15V5a2 2 0 0 1 2-2h10"/>',
  download: '<path d="M12 3v12"/><path d="m7 11 5 5 5-5"/><path d="M4 21h16"/>',
  alert:
    '<path d="M12 9v4"/><path d="M12 17h.01"/><path d="M10.3 3.9 2.4 18a2 2 0 0 0 1.7 3h15.8a2 2 0 0 0 1.7-3L13.7 3.9a2 2 0 0 0-3.4 0z"/>',
  mail: '<rect x="3" y="5" width="18" height="14" rx="2"/><path d="m3 7 9 6 9-6"/>',
  'chevron-down': '<path d="m6 9 6 6 6-6"/>',
  search: '<circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/>',
  key: '<circle cx="8" cy="15" r="4"/><path d="m10.8 12.2 8.2-8.2"/><path d="M15 5l3.5 3.5M17.5 2.5 21 6"/>',
  'check-circle': '<circle cx="12" cy="12" r="9"/><path d="m8.5 12.5 2.5 2.5 4.5-5"/>',
  'more-vertical':
    '<circle cx="12" cy="5" r="1.4"/><circle cx="12" cy="12" r="1.4"/><circle cx="12" cy="19" r="1.4"/>',
  edit: '<path d="M4 20h4l10.5-10.5a2.1 2.1 0 0 0-3-3L5 17z"/><path d="M13.5 6.5l3 3"/>',
  plus: '<path d="M12 5v14"/><path d="M5 12h14"/>',
  'id-card':
    '<rect x="3" y="5" width="18" height="14" rx="2"/><circle cx="8.5" cy="11" r="1.75"/><path d="M5.5 16c.5-1.5 1.6-2.3 3-2.3s2.5.8 3 2.3"/><path d="M14 9.5h4.5M14 12.5h4.5"/>',
  receipt:
    '<path d="M6 3h12v18l-2.5-1.5L13 21l-2.5-1.5L8 21l-2-1.5z"/><path d="M9 8h6M9 11.5h6M9 15h4"/>',
  chart: '<path d="M3 3v18h18"/><path d="M7 15l3.5-4 3 2.5L20 7"/><circle cx="20" cy="7" r="1.3"/>',
  layers:
    '<path d="m12 3 9 5-9 5-9-5z"/><path d="m4.5 12.5 7.5 4.2 7.5-4.2"/><path d="m4.5 16.5 7.5 4.2 7.5-4.2"/>',
  whatsapp:
    '<path d="M3.5 20.5l1.3-4.2A8.5 8.5 0 1 1 8 19.4z"/><path d="M9.2 8.8c0 3 2.6 5.8 5.8 6l1-1.4-2-1-.9.8a4 4 0 0 1-1.8-1.8l.8-.9-1-2z"/>',
  refresh: '<path d="M20 11a8 8 0 1 0-2.3 5.7"/><path d="M20 4v7h-7"/>',
  rotate: '<path d="M4 11a8 8 0 1 1 2.3 5.7"/><path d="M4 4v7h7"/>',
  'zoom-in': '<circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5M11 8v6M8 11h6"/>',
  'zoom-out': '<circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5M8 11h6"/>',
  external:
    '<path d="M14 4h6v6"/><path d="M20 4l-9 9"/><path d="M18 14v5a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V7a1 1 0 0 1 1-1h5"/>',
  clock: '<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/>',
  filter: '<path d="M4 5h16l-6 7.5V19l-4 1.5v-8z"/>',
  history:
    '<path d="M4 12a8 8 0 1 0 2.3-5.7L4 8.5"/><path d="M4 4v4.5h4.5"/><path d="M12 8v4l3 2"/>',
};

const SAFE_ICON_HTML = new Map<IconName, SafeHtml>();

@Component({
  selector: 'app-icon',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <svg
      [attr.width]="size"
      [attr.height]="size"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      stroke-width="1.8"
      stroke-linecap="round"
      stroke-linejoin="round"
      [innerHTML]="path"
    ></svg>
  `,
})
export class IconComponent {
  @Input() name: IconName = 'dashboard';
  @Input() size = 20;

  private readonly sanitizer = inject(DomSanitizer);

  // The SVG path data is a fixed, hardcoded lookup table (ICON_PATHS above),
  // never user input, so trusting it here is safe. Angular's default HTML
  // sanitizer strips <path>/<rect>/<circle> children from an [innerHTML]
  // binding (they aren't in its safe-HTML allowlist), which silently
  // rendered every icon as an empty box — bypassing sanitization for this
  // known-static markup is what actually makes icons paint.
  //
  // The sanitized value is memoized per icon name so the [innerHTML] binding
  // sees a stable reference. Previously the getter re-sanitized on every
  // change-detection pass, so Angular saw a fresh object each time and
  // rewrote the SVG subtree — one wasted DOM write per icon per pass
  // (dozens per template).
  get path(): SafeHtml {
    let cached = SAFE_ICON_HTML.get(this.name);
    if (!cached) {
      cached = this.sanitizer.bypassSecurityTrustHtml(
        ICON_PATHS[this.name] ?? ICON_PATHS.dashboard,
      );
      SAFE_ICON_HTML.set(this.name, cached);
    }
    return cached;
  }
}
