# Stitch v3 redesign — decisions and screen map

The Stitch v3 export (`stitch_design/`, ~26 MB, Tailwind-CDN HTML + `screen.png` per screen)
is a **visual reference only** and is intentionally not committed (D4). The two design-system
docs are copied here: [member](member-design-system.md), [admin](admin-design-system.md).

Porting rules: Angular is still the source of truth for behaviour. Only templates and styles
change; services, guards, routes, forms, validation, feature flags and API contracts do not.
Anything a design shows that the backend cannot provide is dropped, not invented.

## Decisions

| # | Decision | Why |
|---|---|---|
| D1 | Keep **Hind Siliguri** as the single typeface; mono stays the system stack. | batch7 B7-O1 (one family, < 500 kB initial). The member DS Latin fonts (Red Hat Display, Commissioner) have no Bengali glyphs; the admin DS already uses Hind Siliguri. |
| D2 | Pure visual re-skin ships **unflagged**, one commit per phase (revertable). Nav behaviour keeps its existing flags (`nav_five_areas`, `admin_console`). | Flagging ~49 screens would mean two templates each. |
| D3 | **One token set** from the member DS; the admin DS heritage gold becomes `--color-secondary*`. | The two palettes differ by a few hex points of green. |
| D4 | `stitch_design/` stays out of git (`.gitignore`); this map + the DS docs are committed. | Size, CDN scripts, dummy data. |

Tokens: `frontend/src/styles/_tokens.scss` (legacy names alias the v3 palette).
New primitives: `shared/page-header`, `shared/stat-tile`, `shared/status-pill`.

## Screen map

Each design has a desktop (`*_responsive` / `*_web` / bare) and a 390 px (`*_mobile_app` /
`*_mobile`) variant of the **same** Angular page.

### Member

| Design | Route | Angular page |
|---|---|---|
| home_dashboard | `/` (member home) | `features/member/pages/home-status`, `features/dashboard` (flag off) |
| payments | `/payments` | `features/member/pages/payments` |
| make_payment_flow | `/payments`, `/installments`, `/other-fees` | `features/member/pages/{payments,installments,other-fees}`, `shared/payment-method` |
| my_land | `/my-land` | `features/member/pages/hubs`, `features/member/pages/membership` |
| add_property_request | `/property-requests/new` | `features/member/pages/property-request-form` |
| land_boundary_map | `/plot-map` | `features/member/pages/plot-map` |
| map_layer_selector | `/plot-map` (layers panel) | `features/member/pages/plot-map`, `shared/map` |
| neighbor_info | `/neighbours` | `features/member/pages/neighbours` |
| my_profile | `/profile` | `features/member/pages/profile` |
| digital_id_card | ID card modal | id-card modal used by profile/shell |
| change_password | `/change-password` | `features/member/pages/change-password` |
| organization | `/organisation` | `features/member/pages/hubs` |
| elected_committee | `/committee-registry` | `features/management/pages/committee-registry` |
| election | `/elections` | `features/member/pages/elections` |
| notices_events | `/notices`, `/events` | `features/public-pages/{notices,events,upcoming-events}` |
| our_plan | `/roadmap` | `features/member/pages/roadmap` |
| resolution_book | `/resolution-book` | `features/member/pages/resolution-book` |
| fund_transparency | `/fund-transparency` | `features/member/pages/fund-transparency` |
| welfare_fund | `/welfare-fund` | `features/member/pages/welfare-fund` |
| service_sla | `/service-standard` | `features/member/pages/service-standard` |
| complaint_system | `/complaints` | `features/member/pages/complaints` |
| land_protection_complaint | `/complaints/land-protection` | `features/member/pages/complaints` |
| emergency_safety | `/emergency-help` | emergency-help page |

### Admin

| Design | Route (under `/management`) | Angular page |
|---|---|---|
| admin_today_s_tasks | `''` | `management/pages/admin-today` |
| admin_applications | `applications`, `submissions`, `membership-review` | `management/pages/{applications,submissions-list,membership-review}` |
| admin_application_detail | `submissions/:id` | `management/pages/submission-detail`, `shared/application-review` |
| admin_property_requests | `property-requests` | `management/pages/property-requests` |
| admin_payment_verification | `payment-verifications` | `management/pages/payment-verifications` |
| admin_member_directory | `members` | `management/pages/members-list` |
| admin_member_governance | `membership-governance` | `management/pages/membership-governance` |
| admin_roles_permissions | `/roles` | `management/pages/role-management` |
| admin_fee_payments | `fees-management` | `management/pages/fees-management` |
| admin_subscriptions | `installments-management` | `management/pages/installments-management` |
| fee_settings | `fee-settings` | `management/pages/fee-settings` |
| payment_accounts | `payment-accounts` | `management/pages/payment-accounts` |
| financial_management | `finance-management` | `management/pages/finance-management` |
| society_expenses | `society-costs` | `management/pages/society-costs` |
| admin_fund_control_audit | `fund-controls` | `management/pages/fund-controls` |
| admin_asset_register | `asset-register` | `management/pages/asset-register` |
| admin_welfare_programs | `welfare-activities` | `management/pages/welfare-activities` |
| admin_complaints | `complaints-admin` | `management/pages/complaints-admin` |
| admin_election_management | `elections-admin` | `management/pages/elections-admin` |
| admin_constitution_tracker | `amendments-admin` | `management/pages/amendments` |
| plan_management | `roadmap-management` | `management/pages/roadmap-management` |
| notice_management | `notices-management` | `management/pages/notices` |
| event_management | `events-management`, `notices-events` | `management/pages/{events,notices-events}` |
| admin_plot_boundaries | `plot-boundaries` | `management/pages/plot-boundaries` |
| audit_log | `/audit-log` | `management/pages/audit-log` |
| config_lists | `config-lists` | `management/pages/config-lists` |

### No v3 design (tokens + primitives only)

Public registration wizard, applicant status/edit, login / forgot / reset password, public
notice/event detail, petitions, member amendments, cost-shares, picnic payments,
phone-fixes, cache stats, login-readiness, 403.
