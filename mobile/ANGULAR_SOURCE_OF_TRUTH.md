# Angular → Flutter source-of-truth map

The Angular app in `frontend/` is the behavior/design source of truth. For each Flutter screen,
read the Angular files below before changing behavior.

| Flutter page (mobile/lib/features) | Angular source |
|---|---|
| home (public landing page: statistics, notices, events, leaders) | features/home/, features/public-shell/ |
| registration (6-step wizard) | features/public-registration/**, core/services/registration.service.ts, core/models/registration.model.ts |
| auth (login, forgot/reset password) | features/auth/pages/**, core/services/auth.service.ts (ported to lib/core/auth/) |
| applicant: application status, edit and resubmit, change password | features/applicant/ |
| public_content: notices, events | features/public-pages/{notices,events}/, core/services/content.service.ts |
| home: home-status, hubs (my-land, organisation), dashboard | features/member/pages/{home-status,hubs,dashboard}/, features/dashboard/ |
| member: profile, installments, payments, other-fees, cost-shares, change-password, fund-transparency, roadmap, resolution-book, property-request-form | features/member/pages/<same-name>/ |
| governance (member side): complaints, land-protection, elections, petitions, welfare-fund, amendments, membership, service-standard | features/member/pages/<same-name>/, core/services/governance*.ts |
| neighbours | features/member/pages/neighbours/ |
| plot_boundary: plot map, drawing wizard | features/member/pages/plot-map/ |
| plot_boundary: boundary_review_page (`/plot-boundaries`) | features/management/pages/plot-boundaries/ |
| management: today | features/management/pages/admin-today/ |
| management: applications, submissions, submission detail, membership-review, membership-governance, members, phone-fixes, property-requests | features/management/pages/<same-name>/ |
| management: payments console, payment-verifications, fees-management, fee-settings, payment-accounts, installments-management, society-costs, finance-management | features/management/pages/<same-name>/ |
| management: notices-events, notices, events, roadmap-management, config-lists | features/management/pages/<same-name>/ |
| management: complaints-admin, elections-admin, amendments-admin | features/management/pages/{complaints-admin,elections-admin,amendments}/ |
| registers: committee-registry, fund-controls, asset-register, welfare-activities | features/management/pages/<same-name>/ |
| superadmin: roles, audit-log, cache stats, login readiness | features/management/pages/{role-management,audit-log,cache-stats,login-readiness}/ |
| settings (app shell, navigation) | features/shell/ → lib/features/settings/ + lib/core/navigation/ |
| guards/permissions | core/guards/{auth,permission,role}.guard.ts → ported to lib/core/router/guards.dart + lib/core/auth/session.dart |
| theme | src/styles.scss → lib/core/theme/app_theme.dart |
| i18n | public/i18n/{bn,en}.json → lib/l10n/app_{bn,en}.arb (generated via `flutter gen-l10n`) |

API base URL: `--dart-define=API_BASE_URL=...` (default http://localhost:8000/api).
Website address for copied links: `--dart-define=WEB_BASE_URL=...`.
Static uploads: origin with `/api` stripped, per-segment percent-encoding (`AppConfig.fileUrl`).

Old links kept as redirects: `/picnic-payment` and `/fees` → `/other-fees`, `/picnic-payments` → `/fees-management`.

## Where the app differs from the web on purpose

- Roles: saving first lists the changes and asks; the page opens on the first editable role.
- Society costs export: cells that a spreadsheet would run as a formula are written as text.
- Audit report downloads are named by their content (PDF or picture).
- Times use the 24-hour clock.
- Cash is not offered for monthly dues: the server refuses it.
- Plot boundaries: "edit shape" sends `property_id`, which the server requires; search filters on the phone because the server ignores `search`.
- Property edits send the joint-owner fields back unchanged, because approving a request without them clears them.
- Meeting edits hide attendance and decisions, which the server ignores on update; start times are sent as UTC.
- Actions the server would refuse for the signed-in person (missing permission, finished record) are hidden.
- Amendments: the full proposed text is shown before adoption; election steps that cannot be undone ask first.
- Error messages come from the ARB files; raw server text is never shown.
