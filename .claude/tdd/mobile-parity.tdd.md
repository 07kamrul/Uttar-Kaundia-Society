# Mobile parity with the Angular app: test evidence

- **Source plan:** agreed in chat (phases 0–8); there is no `*.plan.md` file. User journeys were written during this work.
- **Tested version:** work-copy commit `8236cd8`, 2026-12-25. The same files are in `mobile/`.
- **Result:** 2,412 tests passed, 0 failed. Line coverage is 88.5% without generated files and 81.9% with them.

The commit ids below belong to a temporary work copy, not to this repository. This report keeps their summary.

## User journeys

1. As an applicant, I want to see why my application came back and correct it, so that I can become a member.
2. As a member, I want to pay dues, cost shares and other fees from my phone, so that I do not need the web app.
3. As a member, I want my ID card, land, meetings, complaints, elections, petitions and fund reports on my phone.
4. As an admin, I want to review members, payments, fees and costs on my phone with the same rules as on the web.
5. As an admin, I want to run meetings, elections, amendments, complaints, committees, roles and plot boundaries.
6. As a visitor, I want to read notices, events and the landing page without signing in.
7. As any user, I want readable Bangla text and numbers, dark mode and large text, and nothing personal left on the phone after signing out.

## Commands

| Purpose | Command |
|---|---|
| All tests with coverage, in three parts | `flutter test --coverage --total-shards 3 --shard-index 0` (then `1` and `2`) |
| Static check | `flutter analyze` |
| Android build | `flutter build apk --debug --dart-define=API_BASE_URL=... --dart-define=APP_FLAVOR=dev` |

## RED and GREEN evidence

| Behaviour | RED | GREEN |
|---|---|---|
| Property request uses society types and keeps co-owners | `941a6d5` missing fields | `a10ccc3` 28 passed |
| Land and organisation hubs, neighbours search, other-fee details | `f0bb283`, `cde3f22` | `f0e4f0a` 49 passed |
| Application review: corrections, history, resend login | `733e8bb` | `5bb0dbf` |
| Member list filters and record details | `93bd1d9` | `059a0cb` |
| Login readiness, helpline, admin menu | `c6a0a9d` missing pages | `c01e995` |
| Meetings: notice, quorum, votes, files | `ff7b791`, `8e4bc56` do not compile | `8e5c976`, `da49576` |
| Plot boundary review | `e67e193` missing page | `e09622c` |
| Checkbox accessibility, one money format | `a60048c` 6 failing | `4dd2753` |
| Theme, text size and language settings | `b281bb4` 9 failing | `1727ecd` |
| Review and security findings | `6d3b65b`, `2f4ce13`, `d91ccb1` | `3a11a07`, `326fcae` 1,057 passed |
| Hub permissions, readable dates, visible save errors | `9354ee1`, `06c2b36`, `f752921` | `548decf`, `e416965` |
| Public notices, events and landing page | `bc5cfe0` does not compile | `36bb61b` |
| Password rules, property removal, share image, CSV | `7bb8853` | `5e7f0a6` 206 targeted tests |
| Committee board, roles page | `e9ae0d0` 13 failing | `d466602` |
| Registration wizard, drafts, audit file name | `139bc6d` 8 failing | `24c6687` |
| Sign-out clean-up, late downloads, refresh spinner | `1f8b6f0` 15 failing | `a669a12` |
| Remaining English digits, payment method name, cost labels | `e6b7bae` 7 failing | `640dea0` 437 related tests |

The last change (`8236cd8`) removed 19 source files that no screen used, 1,058 unused texts and 31 tests of that code. It has no RED step because it adds no behaviour. The full run before it passed 2,443 tests.

## What the tests guarantee

All rows passed in the full run above. Paths are under `mobile/test/`.

| # | Guarantee | Tests | Type |
|---|---|---|---|
| 1 | Applicants see their status and what to correct | `features/applicant` | page, unit |
| 2 | Sign-in, session renewal and password reset work; personal data goes at sign-out | `features/auth`, `core` | page, unit |
| 3 | Members can pay dues and fees, and requests have the fields the server expects | `features/member` | page, unit |
| 4 | Admin screens respect permissions and show failed saves | `features/management`, `features/superadmin` | page, unit |
| 5 | Fund, audit, committee and governance screens read and save correctly | `features/registers`, `features/governance`, `features/membership` | page, unit |
| 6 | Boundaries can be drawn, reviewed and disputed | `features/plot_boundary` | page, unit |
| 7 | Registration steps validate and drafts survive | `features/registration` | page, unit |
| 8 | Counts, dates and money follow the chosen language in the places covered | `conventions`, page tests | source check, page |

## Known gaps

- There are no end-to-end tests. Pages were tested against a simulated server, not the real backend.
- iOS was not built or run, because Xcode and CocoaPods are not usable on this computer.
- Nothing was tested on a physical phone. Camera, location and file sharing need a manual check.
- Not every change was strictly test-first. Many early commits (`d88c8f7`, phases 1–4 and parts of admin money, complaints, elections and amendments) have no separate RED commit. Some page tests were added later for code that already existed.
- One rule in `conventions/source_text_test.dart` was wrong and caused a refresh bug on 10 admin pages in `e416965`. The bug was fixed in `a669a12` and the rule was corrected in `e6b7bae`.
- Tests that waited a fixed time for file work failed on a busy computer. Those found now wait for the result.
