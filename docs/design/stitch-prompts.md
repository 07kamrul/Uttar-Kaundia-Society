# Google Stitch prompt pack — Uttar Kaundia Society

Prompts for redesigning the member/admin web app in Google Stitch. Every field, label,
status and payment method below is taken from the current code and the
`docs/batch*-contract.md` files. Stitch should not invent anything the backend can't do.

**Sources:** `frontend/src/styles/_tokens.scss` (colors), `frontend/public/i18n/bn.json`
(labels), `docs/BUSINESS.md`, `docs/USABILITY_AUDIT.md`, `docs/ux-simplification-audit.md`,
batch contracts 1–7.

---

## How to use this pack

1. **One Stitch project for everything.** Paste prompt **0 (design system)** first, so every
   later screen reuses the same look.
2. **One prompt = one screen** (some prompts ask for 2–4 related screens). Paste each code
   block as it is. Every prompt already contains the style and responsive rules, so it also
   works on its own.
3. **Desktop and mobile:** generate each screen in Stitch's **Web** mode first. Then send
   the follow-up *"Now create the mobile (390px) version of this exact screen"* (or the other
   way round in Mobile/App mode). Keep both.
4. **Iterate with short follow-ups.** Change one thing at a time; see *Follow-up edits* at the
   end. Long multi-change follow-ups make Stitch drop details.
5. **Dummy data only.** Never paste real member names, phone numbers, NIDs or receipts
   into Stitch. It is an external service.
6. **English version:** every prompt ends with an *English variant* line. Send it as a
   follow-up to get the same screen with English labels.
7. **Export:** use Stitch's **Copy to Figma** for design review, and **Export code**
   (HTML/Tailwind) only as a visual reference. The real app is Angular 22. Porting is a
   separate task that must follow `frontend/` rules (i18n keys, permission guards, OnPush).

**Suggested order:** 0 → 5 (member home) → 6 (payments) → 1 → 3 → 4 → 7 → 8 → 9 → 10 → 2 →
11 → 12 → 13 → 14 → 15.

---

## 0. Design system (paste first)

```text
Create a design system / style guide screen for a Bangladeshi community web app: "উত্তর কাউন্দিয়া আবাসন মালিক কল্যাণ সোসাইটি" (Uttar Kaundia Residential Landowners' Welfare Society). The app handles member registration, approval, monthly dues (চাঁদা), land/plot records and committee governance. Main user: a 55-year-old plot owner on a mid-range Android phone with a slow connection. They must finish any task in under a minute without help. Admins (executive committee) use it on laptops.

Brand mood: calm, trustworthy, modern civic. Think a well-made government service crossed with a friendly bank app. Rooted in land and greenery.

Show these sections on one page:
1. Colors, LIGHT theme: page background #FAF8F1 (warm cream), surface/cards #FFFFFF, border #E2DBC5, primary deep emerald #1F3D2A, primary hover #2E5138, primary tint #E5EDE1, gold accent #A9791E (strong #8A611A, tint #F1E4C3) for highlights and badges only, error red #9C3A2C on #F4E1DA, text #1A2A20, muted text #47564A, placeholder #78826F.
2. Colors, DARK theme: background #10140D, surface #181D14, border #2C3324, primary #8FC397, gold #DDBB68, error #E2917E, text #EEF0E5, muted #C2CAB6.
3. Typography: font "Hind Siliguri" (400/600/700) for Bangla and English. Body 16px (18px for long reading), labels 15px semibold, H3 20px, H2 24px, H1 32px, numbers tabular. Show the sample sentence "সদস্যপদের আবেদন থেকে শুরু করে মাসিক চাঁদা পরিশোধ পর্যন্ত — পুরো প্রক্রিয়া এখন অনলাইনে।"
4. Buttons, 48px tall, radius 12px: primary "পেমেন্ট করুন", secondary outline "পেছনে", ghost "বাতিল", danger "প্রত্যাখ্যান", disabled, loading (spinner + "জমা হচ্ছে…"), icon+text.
5. Inputs, 48px tall, label always above, never placeholder-only: text "পূর্ণ নাম", Bangladesh mobile with fixed "+880" prefix, select, date (day / month / year selects), file upload drop zone with "ছবি তুলুন বা ফাইল বেছে নিন", textarea, checkbox, radio cards. Show error state "মোবাইল নম্বর সঠিক নয়" and a helper text.
6. Status chips: "পরিশোধিত" (emerald), "বকেয়া" (red), "যাচাই চলছে" (gold), "আংশিক" (gold outline), "অনুমোদিত", "পর্যালোচনাধীন", "সংশোধন প্রয়োজন", "দেরি হয়েছে" (red), "শীঘ্রই সময় শেষ" (gold).
7. Cards: stat card (label + big number "৳ ১,৫০০"), list card, tile card (big line icon + label), notice card.
8. Navigation: mobile bottom bar with 5 items, labels always visible, 56px tall: হোম · পেমেন্ট · আমার জমি · সংগঠন · আমার প্রোফাইল. Desktop left sidebar with the same 5 items. Floating help pill button "সাহায্য দরকার?". Header language switch "বাংলা | English" as a segmented control.
9. Feedback: skeleton loader card, empty state (line illustration + "এখন কোনো বকেয়া নেই"), error card with "আবার চেষ্টা করুন" button, success toast, offline banner "ইন্টারনেট সংযোগ নেই".

Rules for the whole system: touch targets at least 48px; icons always paired with text; Bangla digits (০১২৩৪৫৬৭৮৯) and ৳ before amounts with thousands separators ("৳ ১২,০০০"); WCAG AA contrast; spacing on an 8px grid; card radius 16px; soft shadows only; outlined line icons; no stock photos of people, no emoji, no heavy gradients, no glassmorphism.
```

*English variant:* "Replace all Bangla sample text with English equivalents: Pay now, Back, Cancel, Reject, Full name, Paid, Due, Under verification, Partial, Approved, Under review, Needs correction, Overdue, Due soon, Home, Payments, My Land, Organisation, My Profile, Need help?"

---

## Public screens

### 1. Landing page (public home)

```text
Design the public landing page for "উত্তর কাউন্দিয়া আবাসন মালিক কল্যাণ সোসাইটি", a residential landowners' welfare society's member portal in Bangladesh.

STYLE: warm cream page #FAF8F1; white cards, 1px border #E2DBC5, radius 16px, soft shadow; primary deep emerald #1F3D2A (hover #2E5138, tint #E5EDE1); gold accent #A9791E for highlights only; red #9C3A2C for errors. Font Hind Siliguri, body 16–18px. Touch targets ≥48px, icon + text together, Bangla digits and ৳ before amounts. Calm, trustworthy civic look, line icons, no stock photos of people, no emoji.

SECTIONS (top to bottom):
1. Header: logo mark + short name "উত্তর কাউন্দিয়া সোসাইটি"; links "নোটিশ", "অনুষ্ঠান"; segmented language switch "বাংলা | English"; outline button "লগইন".
2. Hero: eyebrow "সদস্য ব্যবস্থাপনা পোর্টাল"; headline "উত্তর কাউন্দিয়ার আবাসন মালিক কল্যাণ সোসাইটি"; subtitle "সদস্যপদের আবেদন থেকে শুরু করে মাসিক চাঁদা পরিশোধ পর্যন্ত — পুরো প্রক্রিয়া এখন অনলাইনে। কাগজে আবেদন করার ঝামেলা নেই, অফিসে বারবার যাওয়ার প্রয়োজন নেই।"; primary CTA "সদস্যপদের জন্য আবেদন করুন"; secondary CTA "ইতিমধ্যে সদস্য? লগইন করুন". On the right, a stat card titled "এই মুহূর্তে" with 3 rows: পর্যালোচনাধীন আবেদন ২৪ · নিবন্ধিত সদস্য ৩১২ · মাসিক চাঁদা ৳ ২০০. Behind the hero, a subtle emerald line-art illustration of residential plots and a map grid (no photos).
3. "কীভাবে কাজ করে" with 3 numbered steps: "আবেদন করুন" (ব্যক্তিগত তথ্য, ঠিকানা, জমির বিবরণ ও পেমেন্ট তথ্যসহ ধাপে ধাপে ফর্ম পূরণ করুন।) → "কমিটির পর্যালোচনা" (কার্যনির্বাহী কমিটি ও প্রশাসন প্রতিটি আবেদন যাচাই করে অনুমোদন বা প্রত্যাখ্যান করেন।) → "সদস্য আইডি ও লগইন" (অনুমোদনের পর স্বয়ংক্রিয়ভাবে সদস্য আইডি তৈরি হয় এবং লগইন তথ্য ইস্যু করা হয়।).
4. "সর্বশেষ নোটিশ": 3 notice cards (date like "১২ নভেম্বর ২০২৬", title, 2-line excerpt, "বিস্তারিত →") + "সব নোটিশ দেখুন".
5. "আসন্ন অনুষ্ঠান": 2 event cards with a date block (day + month), title, time, venue.
6. Help strip: "সাহায্য দরকার?" with "ফোন করুন" and "হোয়াটসঅ্যাপ" buttons and office hours text.
7. Footer: full society name, office address placeholder, links (নোটিশ, অনুষ্ঠান, লগইন, আবেদন করুন), copyright.

RESPONSIVE: desktop 1280px, max content width 1200px, hero in 2 columns. Tablet 768px: hero stacks, cards in 2 columns. Mobile 390px: single column, full-width CTAs stacked, stat card below the hero text, header links move into a menu button but "লগইন" stays visible.

DO NOT ADD: pricing, testimonials, blog, newsletter signup, chatbot, social feeds, team photos.
```

*English variant:* "Switch all text to English: Member management portal, Uttar Kaundia Residential Landowners' Welfare Society, Apply for membership, Already a member? Log in, Right now, Applications under review, Registered members, Monthly subscription, Latest notices, Upcoming events, Need help?, Call, WhatsApp."

### 2. Notices & events (list + detail)

```text
Design 2 screens for the public "notices and events" area of a Bangladeshi residential society portal: (A) the list page and (B) a notice detail page.

STYLE: warm cream page #FAF8F1; white cards, 1px border #E2DBC5, radius 16px, soft shadow; primary deep emerald #1F3D2A (tint #E5EDE1); gold accent #A9791E for highlights; red #9C3A2C for urgent. Font Hind Siliguri, body 16–18px. Touch targets ≥48px, Bangla digits. Line icons, no stock photos, no emoji.

Same public header as the landing page (logo, "নোটিশ", "অনুষ্ঠান", "বাংলা | English", "লগইন").

(A) LIST PAGE
- Page title "নোটিশ ও অনুষ্ঠান", with a segmented tab "নোটিশ | অনুষ্ঠান".
- Search field "নোটিশ খুঁজুন…".
- Notices tab: one pinned notice at the top with a gold left border and a "গুরুত্বপূর্ণ" chip, then a list of notice cards: date ("১২ নভেম্বর ২০২৬"), title, 2-line excerpt, paperclip icon + "সংযুক্তি" when a PDF is attached, "বিস্তারিত →".
- Events tab (show as a second frame): event cards with a date block (big day number + short month), title, time "সকাল ১০টা", venue, and "আসন্ন" / "সম্পন্ন" chips.
- Empty state: "এখন কোনো নোটিশ নেই". Pagination: "আরও দেখুন" button.

(B) NOTICE DETAIL
- Back link "← সব নোটিশ", title, date, body text at an 18px reading size with a max line length of about 70 characters, an attachment card ("সংযুক্তি (PDF)" + "ডাউনলোড"), and a "লিংক কপি করুন" button.
- Below it: "আরও নোটিশ" with 3 compact cards.

RESPONSIVE: desktop 1280px: list in a single readable column (max 760px) plus a right sidebar with "আসন্ন অনুষ্ঠান". Mobile 390px: single column, sticky tab bar under the header.

DO NOT ADD: comments, likes, author avatars, social share counters.
```

*English variant:* "Switch all text to English: Notices & Events, Notices, Events, Search notices…, Important, Attachment, Details, Upcoming, Completed, No notices right now, Load more, All notices, Download, Copy link, More notices."

### 3a. Registration wizard — steps 1–2

```text
Design a membership registration wizard for a Bangladeshi residential landowners' society. Users are older landowners on mid-range Android phones, so it must feel easy, safe and forgiving. Generate 2 screens: Step 1 and Step 2.

STYLE: warm cream page #FAF8F1; white cards, 1px border #E2DBC5, radius 16px; primary deep emerald #1F3D2A (tint #E5EDE1); gold accent #A9791E; error red #9C3A2C on #F4E1DA. Font Hind Siliguri, body 16–18px. Inputs 48px tall with labels ALWAYS above (never placeholder-only); required fields marked "*"; Bangla digits. Line icons, no emoji.

WIZARD FRAME (both screens):
- Top: stepper with 6 short labels: সদস্য · সম্পত্তি · নমিনি · পেমেন্ট · স্বাক্ষর · পর্যালোচনা. Show the current step, the completed steps (check mark) and "ধাপ ১ / ৬".
- Small autosave indicator top-right: cloud-check icon + "খসড়া সংরক্ষিত".
- Sticky bottom action bar: "পেছনে" (outline) and "পরবর্তী" (primary).
- Each group of related fields sits in its own card.

STEP 1 — "সদস্যের ব্যক্তিগত তথ্য"
- Card "ছবি": circular photo upload with "ছবি তুলুন বা বেছে নিন" and the hint "সর্বোচ্চ ৩ MB, ছবি নিজে থেকে ছোট করা হবে".
- Card "পরিচয়": পূর্ণ নাম*, পিতা/স্বামীর নাম*, মাতার নাম*, জন্ম তারিখ* (three selects: দিন / মাস / বছর), লিঙ্গ* (radio cards: পুরুষ / নারী / অন্যান্য), জাতীয়তা*, জাতীয় পরিচয়পত্র (NID) নম্বর*, পেশা*.
- Card "যোগাযোগ": মোবাইল* with a fixed "+880" prefix, ইমেইল (helper: "সিদ্ধান্ত ইমেইলে জানানো হবে").
- Card "ঠিকানা": বর্তমান ঠিকানা (বাড়ি, রোড, ডাকঘর, শহর/এলাকা); a checkbox "স্থায়ী ঠিকানা বর্তমান ঠিকানার সাথে একই" (checked, so the permanent-address fields are collapsed); the permanent-address fields are বিভাগ, জেলা, উপজেলা (searchable selects), ডাকঘর, রোড, বাড়ি.
- Show one inline error example: under NID, "এনআইডি নম্বর ১০, ১৩ বা ১৭ সংখ্যার হতে হবে".

STEP 2 — "আবাসন / সম্পত্তির মালিকানা তথ্য"
- A repeatable property card "সম্পত্তি ১" with: সম্পত্তির ধরন* (selectable chips, plus "অন্যান্য" that reveals a text field), খতিয়ান নং*, দাগ নং with two fields CS and RS and a help link "দাগ নম্বর কোথায় পাবো?" (opens a bottom sheet explaining where to find it on the deed), হোল্ডিং নম্বর, জমির পরিমাণ, আমার অংশ, শরিকের সংখ্যা, and a document upload list (দলিল, খতিয়ান, অন্যান্য) with thumbnail, file name and remove.
- Button "+ আরেকটি সম্পত্তি যোগ করুন".
- Info note: "দাগ নম্বর জানা না থাকলে পরে অফিসে দিতে পারবেন".

RESPONSIVE: desktop 1280px: the stepper becomes a vertical list in a left column (with short descriptions), the form is in the center (max 720px), and the right column shows a "সাহায্য" card with a phone number and tips. Mobile 390px: horizontal compact stepper (current label only + progress bar), single column, sticky bottom bar above the safe area.

DO NOT ADD: social login, CAPTCHA, fields not listed above.
```

*English variant:* "Switch all text to English: Member, Property, Nominee, Payment, Signature, Review, Step 1 of 6, Draft saved, Back, Next, Photo, Full name, Father's/Husband's name, Mother's name, Date of birth, Gender, Nationality, NID number, Occupation, Mobile, Email, Present address, Permanent address same as present, Division, District, Upazila, Post office, Road, House, Property type, Khatian no., Dag no., Holding number, Land quantity, My share, Number of co-owners, Add another property, Where do I find the dag number?"

### 3b. Registration wizard — steps 3–6 + confirmation

```text
Continue the same registration wizard (same stepper, autosave chip "খসড়া সংরক্ষিত", sticky "পেছনে" / "পরবর্তী" bar, same style). Generate 4 screens: Step 3, Step 4, Step 6 (review) and the success screen. Step 5 can be a small inset.

STYLE: warm cream page #FAF8F1; white cards, border #E2DBC5, radius 16px; primary emerald #1F3D2A (tint #E5EDE1); gold #A9791E; error red #9C3A2C. Font Hind Siliguri, body 16–18px; inputs 48px, labels above; Bangla digits; ৳ before amounts.

STEP 3 — "জরুরি যোগাযোগ ও নমিনি"
- Card "জরুরি যোগাযোগ": নাম*, সম্পর্ক* (select), মোবাইল* (+880), ঠিকানা.
- Card "নমিনি": checkbox "জরুরি যোগাযোগের তথ্য থেকে একই তথ্য ব্যবহার করুন"; a nominee card with নাম*, সম্পর্ক*, মোবাইল, ঠিকানা; "+ আরেকজন নমিনি যোগ করুন".

STEP 4 — "পেমেন্টের তথ্য"
- Read-only fee summary: ভর্তি ফি ৳ ১,০০০ · মাসিক চাঁদা ৳ ২০০ · মোট ৳ ১,২০০.
- "কীভাবে দিলেন?": payment method radio cards with logo placeholders: বিকাশ, নগদ, রকেট, ব্যাংক, নগদ টাকা, অন্যান্য. The selected card shows the society's account number ("০১৭XX-XXXXXX") with a "কপি" button.
- Field label changes with the method: "ট্রানজেকশন আইডি (TrxID)" for বিকাশ/নগদ/রকেট, "রসিদ নম্বর" otherwise.
- Screenshot/receipt upload: "পেমেন্টের স্ক্রিনশট দিন".
- Note: "বিদেশ থেকে পাঠালে প্রেরকের নম্বর ও দেশ উল্লেখ করুন".

STEP 5 — "অঙ্গীকার ও স্বাক্ষর" (small inset frame): short declaration text, a checkbox "আমি উপরের তথ্য সত্য বলে ঘোষণা করছি", and a signature pad ("এখানে আঙুল দিয়ে সই করুন") with a "মুছুন" button.

STEP 6 — "পর্যালোচনা"
- Collapsible summary cards per section (সদস্য, ঠিকানা, সম্পত্তি, জরুরি যোগাযোগ ও নমিনি, পেমেন্ট, স্বাক্ষর), each with an "সম্পাদনা" link.
- One card shows a warning: "দাগ নম্বর দেওয়া হয়নি — পরে অফিসে দিতে হবে" (gold).
- Final button "আবেদন জমা দিন" (primary, full width on mobile).

SUCCESS SCREEN
- Big emerald check, "আপনার আবেদন জমা হয়েছে", reference number "আবেদন নং: ২০২৬-০৪১৮".
- "এরপর কী হবে" timeline: কমিটি যাচাই করবে → সিদ্ধান্ত ইমেইলে জানানো হবে → অনুমোদন হলে সদস্য আইডি ও লগইন তথ্য পাবেন.
- Buttons "হোমে ফিরুন" and "আবেদনের অবস্থা দেখুন".

RESPONSIVE: desktop: vertical stepper on the left, form center (max 720px), help card on the right. Mobile 390px: single column, sticky bottom bar, the success screen centered.
```

*English variant:* "Switch all text to English: Emergency contact & nominee, Name, Relation, Mobile, Address, Use emergency contact details, Add another nominee, Payment information, Admission fee, Monthly subscription, Total, How did you pay?, bKash, Nagad, Rocket, Bank, Cash, Other, Copy, Transaction ID (TrxID), Receipt number, Upload payment screenshot, Declaration & signature, Sign here with your finger, Clear, Review, Edit, Submit application, Your application has been submitted, What happens next, Back to home, View application status."

### 4. Login + forgot password + reset password

```text
Design 3 screens for the sign-in flow of a Bangladeshi residential society portal: (A) Login, (B) Forgot password, (C) Reset password. Users include older members and committee admins. It should feel secure but friendly.

STYLE: warm cream page #FAF8F1 with a subtle emerald line-art plot map pattern at low opacity; centered white card (max 440px), radius 16px, soft shadow; primary deep emerald #1F3D2A; error red #9C3A2C on #F4E1DA; Font Hind Siliguri, body 16–18px; inputs 48px, labels above; line icons; no emoji.

(A) LOGIN
- Logo, title "লগইন করুন", subtitle "সদস্য অথবা প্রশাসক হিসেবে প্রবেশ করুন".
- Field "মোবাইল / ইমেইল / সদস্য আইডি" with the helper "বিদেশি নম্বর হলে + ও দেশের কোড সহ লিখুন".
- Field "পাসওয়ার্ড" with an eye toggle ("পাসওয়ার্ড দেখুন"); link "পাসওয়ার্ড ভুলে গেছেন?" aligned right.
- Primary full-width button "প্রবেশ করুন" (also show the loading state "লগইন হচ্ছে...").
- Divider, "এখনো সদস্য নন?" + outline button "নতুন সদস্য নিবন্ধন করুন"; small link "← হোমে ফিরুন".
- Language switch "বাংলা | English" in the top-right corner.
- Show 3 error banner variants as small stacked insets: "মোবাইল/ইমেইল/সদস্য আইডি অথবা পাসওয়ার্ড সঠিক নয়"; "অনেকবার চেষ্টা হয়েছে, ১৫ মিনিট পরে আবার চেষ্টা করুন" (gold, with a clock icon); "ইন্টারনেট সংযোগ নেই" (offline).

(B) FORGOT PASSWORD
- Title "পাসওয়ার্ড ভুলে গেছেন?", short explanation that a reset link will be sent by email, field "ইমেইল", button "রিসেট লিংক পাঠান", and a success state "ইমেইল চেক করুন" with a mail illustration. Note: email only, no SMS/OTP.

(C) RESET PASSWORD
- "নতুন পাসওয়ার্ড" and "নতুন পাসওয়ার্ড আবার লিখুন" fields with eye toggles; a live checklist "কমপক্ষে ৮ অক্ষর" and "সহজে অনুমান করা যায় এমন পাসওয়ার্ড নয়"; button "পাসওয়ার্ড সেট করুন".

RESPONSIVE: desktop 1280px: split layout, with a left emerald brand panel (society name, 3 short trust points: নিরাপদ লগইন, আপনার তথ্য সুরক্ষিত, যেকোনো সময় চাঁদার হিসাব) and the form card on the right. Mobile 390px: form only, full width, logo on top.

DO NOT ADD: social login buttons, OTP/SMS fields, "remember me" checkbox, CAPTCHA.
```

*English variant:* "Switch all text to English: Log in, Sign in as a member or administrator, Mobile / Email / Member ID, For a foreign number include + and country code, Password, Forgot password?, Sign in, Signing in..., Not a member yet?, Register as a new member, Back to home, Incorrect mobile/email/member ID or password, Too many attempts, try again in 15 minutes, No internet connection, Send reset link, Check your email, New password, Confirm new password, At least 8 characters, Set password."

---

## Member screens

### 5. Member home — "আমার অবস্থা" (with app shell)

```text
Design the logged-in member HOME screen and the app shell for a Bangladeshi residential society app. The goal: in 5 seconds a 55-year-old member knows "am I OK, and what should I do next?". No tables on this screen.

STYLE: warm cream page #FAF8F1; white cards, 1px border #E2DBC5, radius 16px, soft shadow; primary deep emerald #1F3D2A (hover #2E5138, tint #E5EDE1); gold #A9791E for highlights; red #9C3A2C for dues. Font Hind Siliguri, body 16–18px, big numbers 28–32px. Touch targets ≥48px, icon + text always, Bangla digits, ৳ before amounts. Line icons, no emoji, no stock photos.

APP SHELL
- Header: logo + "উত্তর কাউন্দিয়া সোসাইটি", the "বাংলা | English" switch, and an avatar menu (আমার প্রোফাইল, পাসওয়ার্ড পরিবর্তন, বের হোন).
- Mobile (<960px): fixed bottom bar with 5 items, labels always shown, 56px tall: হোম (active) · পেমেন্ট · আমার জমি · সংগঠন · আমার প্রোফাইল. Desktop: left sidebar with the same 5 items, plus a collapse button "মেনু ছোট করুন".
- Floating pill button "সাহায্য দরকার?" bottom-right (above the bottom bar on mobile). Show its open state as an inset: a bottom sheet with "ফোন করুন", "হোয়াটসঅ্যাপ", "হেল্প ডেস্ক".

HOME CONTENT
1. Greeting: "শুভ সকাল, মোঃ রফিকুল ইসলাম" + member ID chip "KAM-2026-0042".
2. Status card "আমার অবস্থা" (largest card, gold left border) with the label "পরবর্তী ধাপ" and the message "বকেয়া ৳ ৬০০ — পেমেন্ট করুন", plus a big primary button "পেমেন্ট করুন". Also show the other 3 states as small insets: "অফিস যাচাই করছে" (gold, hourglass), "অফিসে দাগ নম্বর দিন" (gold, document icon), "সব ঠিক আছে" (emerald, check).
3. Card "আমার বকেয়া": ৳ ৬০০ in red, and below it "পরিশোধ করেছি ৳ ১২,০০০" plus a gold chip "যাচাই চলছে ৳ ২০০"; link "সব পেমেন্ট দেখুন →".
4. Card "সর্বশেষ নোটিশ": date, title, 1-line excerpt, "বিস্তারিত →".
5. Card "পরবর্তী অনুষ্ঠান": date block, title, time, venue.
6. A 2×3 grid of big tile buttons (line icon + label): পেমেন্ট করুন · আইডি কার্ড · আমার জমি · জমির সীমানা ম্যাপ · অভিযোগ / সাহায্য · সভার সিদ্ধান্ত.
- Each card loads on its own. Show one card in its skeleton state and one in its error state ("তথ্য লোড করা যায়নি।" + "আবার চেষ্টা করুন").

RESPONSIVE: mobile 390px: single column in the order above, tiles 2 per row. Tablet 768px: 2 columns. Desktop 1280px: sidebar plus a 12-column grid, where the status card spans 8 columns, the dues card spans 4, the notice and event cards sit side by side, and the tiles become a 6-across row.

DO NOT ADD: notification bell, chat, charts, ads, social feed, wallet balance.
```

*English variant:* "Switch all text to English: Home, Payments, My Land, Organisation, My Profile, Need help?, Call, WhatsApp, Help desk, Good morning, My status, Next step, Due ৳600 — Pay now, Office is verifying, Give your dag number to the office, All good, My dues, Paid, Under verification, Latest notice, Next event, ID card, Plot map, Complaints / Help, Meeting decisions, Could not load data, Try again."

### 6. Payments — one page + 3-step pay sheet

```text
Design the member PAYMENTS screen and its 3-step "pay" flow for a Bangladeshi residential society app. Members pay monthly dues (কিস্তি), other fees such as picnic fees (অন্যান্য ফি) and shared society costs (খরচের ভাগ) through bKash/Nagad/Rocket/bank/cash. They then submit the transaction ID and a screenshot, and an admin verifies it. Target: from Home to submitted in 4 taps. Generate 4 screens: Payments page, Step 1, Step 2, Step 3 + success.

STYLE: warm cream page #FAF8F1; white cards, border #E2DBC5, radius 16px; primary emerald #1F3D2A (tint #E5EDE1); gold #A9791E; red #9C3A2C for dues. Font Hind Siliguri, body 16–18px, amounts 28px tabular. Touch targets ≥48px, Bangla digits, ৳ before amounts. Same app shell as Home (bottom bar on mobile with "পেমেন্ট" active, sidebar on desktop).

PAYMENTS PAGE "পেমেন্ট"
- 2 summary cards: "আমার বকেয়া ৳ ৬০০" (red) and "পরিশোধ করেছি ৳ ১২,০০০" (emerald), plus a gold chip "যাচাই চলছে ৳ ২০০".
- Big primary button "পেমেন্ট করুন".
- "বকেয়া" list: rows with title ("নভেম্বর ২০২৬ — মাসিক চাঁদা", "রাস্তা সংস্কার — খরচের ভাগ"), amount, due date, and a kind chip (কিস্তি / খরচের ভাগ).
- "ইতিহাস" section with 2 rows of filter chips: kind (সব · কিস্তি · অন্যান্য ফি · খরচের ভাগ) and status (যাচাই চলছে · গৃহীত · বাতিল · জমা হয়েছে). Items show title, amount, method, TrxID, date and a status chip; one rejected item shows "বাতিল — কারণ: TrxID মিলছে না" in red. "আরও দেখুন" pagination.
- Empty state: "এখন কোনো বকেয়া নেই" with a calm illustration.

PAY SHEET (bottom sheet on mobile, centered modal on desktop) with a progress bar "ধাপ ১ / ৩":
STEP 1 "কিসের জন্য দিচ্ছেন?": dues listed with checkboxes pre-ticked; below them the fee types (for example "পিকনিক ফি ৳ ৫০০ / জন") with an "অতিরিক্ত সদস্য" − / + stepper (০ to ৫) and a custom amount field where allowed; sticky live total "সর্বমোট ৳ ১,১০০"; button "পরবর্তী".
STEP 2 "কীভাবে দিলেন?": method cards (বিকাশ, নগদ, রকেট, ব্যাংক, নগদ টাকা, অন্যান্য). The selected card expands to show the society account number with a large "কপি" button. Fields: "ট্রানজেকশন আইডি (TrxID)" (or "রসিদ নম্বর" for bank/cash), "পরিশোধের তারিখ" (defaults to today), screenshot upload, optional "প্রেরকের নম্বর", optional note; and the note "বিদেশ থেকে পাঠালে প্রেরকের নম্বর ও দেশ লিখুন".
STEP 3 "নিশ্চিত করুন": a summary of items, method, TrxID and screenshot thumbnail; primary button "জমা দিন".
SUCCESS: check icon, "আপনার পেমেন্ট জমা হয়েছে — অফিস যাচাই করবে". Also show a partial-failure inset: "২টির মধ্যে ১টি জমা হয়েছে", where the failed item stays selected with "আবার চেষ্টা করুন".

RESPONSIVE: mobile 390px: single column, history as cards, the sheet at full height with a sticky footer button. Desktop 1280px: summary cards in a row, dues and history side by side (history as a table with columns: বিবরণ, ধরন, পরিমাণ, মাধ্যম, TrxID, তারিখ, অবস্থা), and the pay flow as a 560px modal.

DO NOT ADD: card payment gateway, saved cards, auto-debit, wallet top-up.
```

*English variant:* "Switch all text to English: Payments, My dues, Paid, Under verification, Pay now, Dues, History, All, Installment, Other fee, Cost share, Accepted, Rejected — reason:, Recorded, No dues right now, What are you paying for?, Extra members, Total, Next, How did you pay?, Copy, Transaction ID (TrxID), Receipt number, Payment date, Upload screenshot, Sender number, Confirm, Submit, Your payment was submitted — the office will verify it, 1 of 2 submitted, Try again."

### 7. My land — hub + plot map

```text
Design 2 screens for the member "আমার জমি" (My Land) area of a Bangladeshi residential society app: (A) the hub page and (B) the full-screen plot boundary map.

STYLE: warm cream page #FAF8F1; white cards, border #E2DBC5, radius 16px; primary emerald #1F3D2A (tint #E5EDE1); gold #A9791E highlights the member's own plot; red #9C3A2C. Font Hind Siliguri, body 16–18px. Touch targets ≥48px, Bangla digits. Same app shell (bottom bar with "আমার জমি" active on mobile, sidebar on desktop).

(A) HUB "আমার জমি"
- Property cards (2 examples): property type chip (e.g. "আবাসিক প্লট"), খতিয়ান নং ১২৩৪, দাগ নং CS ৫৬৭ / RS ৮৯০, জমির পরিমাণ ৫ শতাংশ, আমার অংশ ৫ শতাংশ, শরিক ১ জন, and a status chip: "অনুমোদিত" / "যাচাই চলছে" / "দাগ নম্বর দরকার" (gold). Each card has "বিস্তারিত" and "সম্পাদনার অনুরোধ".
- Document checklist card "কাগজপত্র": rows with a check or missing icon (দলিল ✓, খতিয়ান ✓, পর্চা — বাকি) and an "আপলোড করুন" action on the missing ones.
- Primary button "+ নতুন সম্পত্তির আবেদন".
- 2 large tiles: "জমির সীমানা ম্যাপ" (map icon) and "প্রতিবেশী তথ্য" (people icon).

(B) PLOT MAP "জমির সীমানা ম্যাপ"
- Full-bleed map (light basemap) showing plot polygons with thin emerald outlines; the member's own plot is filled in gold with the label "আমার প্লট".
- Top floating bar: back button, search field "দাগ নম্বর দিয়ে খুঁজুন", and a "লেয়ার" button that opens a popover with toggles: স্যাটেলাইট / সাধারণ ম্যাপ, প্লট সীমানা, দাগ নম্বর লেবেল, রাস্তা.
- Right-side zoom +/−, "আমার অবস্থান", "আমার প্লটে যান" buttons (48px).
- Legend chip row: আমার প্লট (gold) · অন্যান্য প্লট (emerald outline) · যাচাই চলছে (dashed).
- Tapping a plot opens a bottom sheet: দাগ নং, খতিয়ান, area, "সীমানা যাচাই চলছে" status, "সীমানা ঠিক নেই? জানান" button.
- Slow-network note: a small banner "ম্যাপ লোড হচ্ছে… ডেটা সাশ্রয় মোড চালু" in a skeleton state.

RESPONSIVE: mobile 390px: hub single column; map full screen with a draggable bottom sheet. Desktop 1280px: hub as 2-column cards; map with a left 360px panel listing my plots and plot details instead of a bottom sheet.

DO NOT ADD: buying/selling, prices, 3D buildings, street-view.
```

*English variant:* "Switch all text to English: My Land, Residential plot, Khatian no., Dag no., Land quantity, My share, Co-owners, Approved, Under verification, Dag number needed, Details, Request edit, Documents, Deed, Upload, New property request, Plot boundary map, Neighbours, Search by dag number, Layers, Satellite, Street map, Plot boundaries, Dag labels, Roads, My location, Go to my plot, My plot, Other plots, Boundary wrong? Report it."

### 8. Organisation hub + income & expense report

```text
Design 2 screens for the member "সংগঠন" (Organisation) area of a Bangladeshi residential society app: (A) the hub of tiles and (B) the read-only "আয়-ব্যয়ের হিসাব" (fund transparency) report page.

STYLE: warm cream page #FAF8F1; white cards, border #E2DBC5, radius 16px; primary emerald #1F3D2A (tint #E5EDE1); gold #A9791E; red #9C3A2C. Font Hind Siliguri, body 16–18px. Touch targets ≥48px, Bangla digits, ৳ before amounts. Same app shell ("সংগঠন" active).

(A) HUB "সংগঠন"
- A pinned banner at the top (shown only during an election): gold card "নির্বাচন চলছে" with the election name, the closing date and a "বিস্তারিত দেখুন" button.
- Grid of large tiles (line icon + title + 1-line description + optional count badge):
  নোটিশ (৩ নতুন) · অনুষ্ঠান · সভার সিদ্ধান্ত · আয়-ব্যয়ের হিসাব · আমাদের পরিকল্পনা · নির্বাচন · কল্যাণ তহবিল · অভিযোগ / সাহায্য.
- An "আরও" section with smaller list rows: পিটিশন · গঠনতন্ত্র সংশোধনী.

(B) "আয়-ব্যয়ের হিসাব"
- Subtitle explaining that these are the society's published financial reports, read-only.
- Filter bar: year select "২০২৬", period chips (সব · ত্রৈমাসিক · বার্ষিক).
- 3 summary cards: মোট আয় ৳ ৪,২০,০০০ · মোট ব্যয় ৳ ৩,১০,০০০ · অবশিষ্ট ৳ ১,১০,০০০.
- A simple bar chart of income vs expense by month (2 colors: emerald for income, gold for expense) with a Bangla month axis.
- Expense breakdown as a horizontal bar list (রাস্তা সংস্কার, নিরাপত্তা, অফিস খরচ, কল্যাণ কার্যক্রম).
- Published report list: report title, period, published date, and "দেখুন" / "ডাউনলোড (PDF)" buttons; a preview panel.
- Empty state: "এখনো কোনো হিসাব প্রকাশিত হয়নি".

RESPONSIVE: mobile 390px: tiles 2 per row, summary cards stacked, chart scrolls horizontally. Desktop 1280px: tiles 4 per row; report page with charts in 2 columns and the report list + preview side by side.

DO NOT ADD: editing controls, donation buttons, comments.
```

*English variant:* "Switch all text to English: Organisation, Election in progress, View details, Notices, Events, Meeting decisions, Income & expense, Our plan, Elections, Welfare fund, Complaints / Help, More, Petitions, Constitution amendments, Total income, Total expense, Balance, Quarterly, Yearly, View, Download (PDF), No reports published yet."

### 9. Profile + digital member ID card

```text
Design 2 screens for a Bangladeshi residential society app: (A) the member PROFILE page and (B) the digital MEMBER ID CARD viewer (front and back).

STYLE: warm cream page #FAF8F1; white cards, border #E2DBC5, radius 16px; primary emerald #1F3D2A (tint #E5EDE1); gold #A9791E; red #9C3A2C. Font Hind Siliguri, body 16–18px. Touch targets ≥48px, Bangla digits. Same app shell ("আমার প্রোফাইল" active).

(A) PROFILE "আমার প্রোফাইল"
- Header card: large round photo, name "মোঃ রফিকুল ইসলাম", member ID "KAM-2026-0042", status chip "সদস্য" (emerald), and buttons "আইডি কার্ড" (primary) and "প্রোফাইল সম্পাদনা".
- Sections as cards with label/value rows: "ব্যক্তিগত তথ্য" (পিতা/স্বামী, মাতা, জন্ম তারিখ, লিঙ্গ, এনআইডি masked as "XXXX XXX 4521", পেশা); "যোগাযোগ" (মোবাইল, ইমেইল); "ঠিকানা" (বর্তমান, স্থায়ী — "একই — স্থায়ী ঠিকানার অনুরূপ"); "জরুরি যোগাযোগ"; "নমিনি"; "আমার সদস্যপদ" (ইস্যুর তারিখ, রসিদ নম্বর, link "সদস্যপদের বিস্তারিত").
- Card "প্রদর্শন" (display settings): theme segmented "হালকা থিম | গাঢ় থিম", text size "ছোট | মাঝারি | বড়", toggle "ডেটা সাশ্রয় মোড", language "বাংলা | English".
- Card "নিরাপত্তা": "পাসওয়ার্ড পরিবর্তন" row; red outline "বের হোন" button at the bottom.

(B) ID CARD "সদস্য পরিচয়পত্র" (modal on desktop, full screen on mobile)
- A credit-card-ratio card (85.6 × 54) with a toggle "সামনের পিঠ | পিছনের পিঠ".
- FRONT: emerald header band with the society logo, "উত্তর কাউন্দিয়া আবাসন মালিক কল্যাণ সোসাইটি", and "Member ID Card"; photo; name; member ID in large tabular digits; status "সদস্য"; a QR code with "কিউআর কোড দিয়ে যাচাই করা যায়"; a subtle gold guilloche or plot-line pattern in the background; footer "সদস্য পরিচয়পত্র · ২০২৬".
- BACK: sections "ব্যক্তিগত তথ্য" (পিতা/স্বামী, জন্ম তারিখ, এনআইডি), "যোগাযোগ" (মোবাইল, ঠিকানা, জরুরি যোগাযোগ), "সদস্যপদ" (ইস্যুর তারিখ, রসিদ নম্বর); small terms text "এই কার্ডটি উত্তর কাউন্দিয়া আবাসন মালিক কল্যাণ সোসাইটির সম্পত্তি…"; signature line "কর্তৃপক্ষ".
- Below the card: primary button "কার্ড ডাউনলোড (PNG)" (with loading state "তৈরি হচ্ছে..."), and "বন্ধ করুন".

RESPONSIVE: mobile 390px: profile single column; the ID card fills the width and can be flipped with a tap. Desktop 1280px: profile in 2 columns (header + settings on the left, info sections on the right); the ID card modal shows front and back side by side.

DO NOT ADD: social links, followers, achievements, a wallet.
```

*English variant:* "Switch all text to English: My Profile, Member, ID card, Edit profile, Personal information, Father/Husband, Mother, Date of birth, Gender, NID, Occupation, Contact, Mobile, Email, Address, Present, Permanent — same as present, Emergency contact, Nominee, My membership, Issued on, Receipt number, Display, Light theme, Dark theme, Text size, Small, Medium, Large, Data saver mode, Language, Security, Change password, Log out, Member ID Card, Front, Back, Verifiable by QR code, Authority, Download card (PNG), Preparing..., Close."

### 10. Applicant status (logged in, not yet approved)

```text
Design the APPLICATION STATUS screen for a person who registered with a Bangladeshi residential society and is waiting for committee approval. They can log in but are not yet a member. Show 3 state variants of the same screen: (A) under review, (B) needs correction, (C) resubmitted.

STYLE: warm cream page #FAF8F1; white cards, border #E2DBC5, radius 16px; primary emerald #1F3D2A (tint #E5EDE1); gold #A9791E; red #9C3A2C on #F4E1DA. Font Hind Siliguri, body 16–18px. Touch targets ≥48px, Bangla digits.

LAYOUT
- Minimal header: logo + society name, "বাংলা | English" switch, and a menu with "পাসওয়ার্ড পরিবর্তন" and "লগআউট". No bottom bar.
- Kicker "সদস্যপদের আবেদন", the applicant's name, application date "জমা: ৫ নভেম্বর ২০২৬".
- A large status card:
  (A) chip "পর্যালোচনাধীন" (gold, hourglass): "কমিটি আপনার আবেদন যাচাই করছে। সিদ্ধান্ত ইমেইলে জানানো হবে; অনুমোদিত হলে আপনি সদস্য আইডি পাবেন।"
  (B) chip "সংশোধন প্রয়োজন" (red): heading "আপনার আবেদনে কিছু সংশোধন প্রয়োজন", a "কারণ" box ("দলিলের ছবি অস্পষ্ট; দাগ নম্বর মিলছে না"), a checklist of the exact sections to fix, and the primary CTA "সংশোধন করে পুনরায় জমা দিন".
  (C) emerald info banner "ধন্যবাদ! আপনার সংশোধিত আবেদন পর্যালোচনার জন্য পাঠানো হয়েছে।" + heading "আপনার সংশোধিত আবেদন পর্যালোচনাধীন".
- A vertical timeline "পর্যালোচনার ইতিহাস": জমা হয়েছে → সংশোধনের জন্য ফেরত (with date + reason) → পুনরায় জমা → অনুমোদিত (upcoming, greyed).
- Help card: "প্রশ্ন আছে? অফিসে ফোন করুন" with a call button.
- Loading state "আপনার আবেদন লোড হচ্ছে…" and an error state "আবেদন লোড করা যায়নি। সংযোগ পরীক্ষা করে আবার চেষ্টা করুন।" + "আবার চেষ্টা করুন" as small insets.

RESPONSIVE: mobile 390px single column. Desktop 1280px: centered 760px column with the timeline beside the status card.
```

*English variant:* "Switch all text to English: Membership application, Submitted, Under review, Needs correction, Your application needs some corrections, Reason, Correct and resubmit, Thank you! Your corrected application was sent for review, Review history, Returned for correction, Resubmitted, Approved, Questions? Call the office, Change password, Log out, Loading your application…, Could not load the application. Check your connection and try again., Try again."

---

## Admin screens

### 11. Admin "আজকের কাজ" (today) dashboard + admin shell

```text
Design the ADMIN home dashboard "আজকের কাজ" (Today's work) and the admin shell for a Bangladeshi residential society's management console. Users are executive committee members and office administrators on laptops (and sometimes phones). The goal: see every pending queue at a glance and jump straight into it.

STYLE: warm cream page #FAF8F1; white cards, border #E2DBC5, radius 16px; primary emerald #1F3D2A (tint #E5EDE1); gold #A9791E for "due soon"; red #9C3A2C for "overdue". Font Hind Siliguri, body 16px, KPI numbers 32px tabular. Touch targets ≥44px, Bangla digits. Line icons; dense but calm.

ADMIN SHELL
- Left sidebar (desktop) with grouped, collapsible sections:
  "আজকের কাজ" (active);
  "আবেদন ও সদস্য": আবেদন, সদস্য তালিকা, সদস্য শাসন, ফোন নম্বর ঠিক করুন;
  "টাকা-পয়সা": পেমেন্ট যাচাই (badge ৭), আর্থিক ব্যবস্থাপনা, ফি সেটিংস, সোসাইটি খরচ, পেমেন্ট অ্যাকাউন্ট;
  "সংগঠন": নোটিশ ও অনুষ্ঠান, অভিযোগ ব্যবস্থাপনা, নির্বাচন ব্যবস্থাপনা, নির্বাচিত কমিটি, প্লট সীমানা;
  "সেটিংস": ভূমিকা ও অনুমতি, অডিট লগ;
  "Advanced" (collapsed).
  A search box "মেনু খুঁজুন…" at the top of the sidebar; the admin's name + role at the bottom.
- Top bar: global search "নাম / মোবাইল / সদস্য আইডি" (results dropdown with member rows), the "বাংলা | English" switch, and an avatar menu.

DASHBOARD CONTENT
- Title "আজকের কাজ", "সর্বশেষ হালনাগাদ: সকাল ৮:০০", refresh icon.
- Grid of queue cards (icon, title, big count, short breakdown, "দেখুন →"):
  আবেদন ৬ (নতুন নিবন্ধন ৪ · সদস্যপদের আবেদন ২) · দাগ দরকার ১ · পেমেন্ট যাচাই ৭ (কিস্তি ৫ · খরচের ভাগ ২) · অভিযোগ ৫ (red chip "দেরি হয়েছে ২", gold chip "শীঘ্রই সময় শেষ ১") · সম্পত্তির অনুরোধ ৩ · সীমানা যাচাই ২ · কমিটির মেয়াদ শেষ হচ্ছে (১৫ দিন বাকি) · ফোন নম্বর ঠিক করুন ১২.
- Sort the cards so that overdue items come first; a card with count ০ looks muted with "সব শেষ ✓".
- Empty state (inset): "আজ কোনো জমে থাকা কাজ নেই" with a calm illustration.
- Error state (inset): "তথ্য আনা যায়নি। আবার চেষ্টা করুন।"

RESPONSIVE: desktop 1280px: sidebar 272px + a 3-column card grid. Tablet: sidebar collapses to icons, 2-column grid. Mobile 390px: the sidebar becomes a drawer behind a menu button, cards are single column, and the search stays at the top.

DO NOT ADD: revenue charts on this page, user avatars wall, chat, AI assistant.
```

*English variant:* "Switch all text to English: Today's work, Last updated, Applications, New registrations, Membership applications, Dag needed, Payment verification, Installment, Cost share, Complaints, Overdue, Due soon, Property requests, Boundary checks, Committee term ending, Fix phone numbers, View, All done, Nothing pending today, Applications & members, Money, Organisation, Settings, Search menu…, Name / mobile / member ID."

### 12. Applications review — queue + detail + decision dialogs

```text
Design 3 screens for the admin APPLICATION REVIEW flow of a Bangladeshi residential society console: (A) the queue, (B) the application detail, (C) the decision dialogs. Approvals create a member ID (KAM-{year}-{seq}) and login credentials. Returning an application for correction REQUIRES a reason (audit trail).

STYLE: warm cream page #FAF8F1; white cards, border #E2DBC5, radius 16px; primary emerald #1F3D2A (tint #E5EDE1); gold #A9791E; red #9C3A2C. Font Hind Siliguri, body 16px. Bangla digits. Same admin shell (sidebar "আবেদন" active).

(A) QUEUE "আবেদন"
- Tabs "নতুন নিবন্ধন (৪) | সদস্যপদের আবেদন (২)".
- Search "নাম / মোবাইল / সদস্য আইডি", status chips (পর্যালোচনাধীন · সংশোধনের জন্য ফেরত · অনুমোদিত), sort "পুরোনো আগে".
- Table (desktop): photo, নাম, মোবাইল, জমার তারিখ, সম্পত্তি (count), a "দাগ দরকার" gold badge when it applies, অবস্থা, waiting time ("৩ দিন"). Rows are clickable.
- Empty state "কোনো আবেদন বাকি নেই".

(B) DETAIL
- Sticky header: back, applicant photo + name + application no., status chip, and actions "সংশোধনের জন্য ফেরত" (outline red) and "অনুমোদন করুন" (primary).
- Left/main column, section cards with label/value grids: ব্যক্তিগত তথ্য (with the NID), ঠিকানা (বর্তমান/স্থায়ী), সম্পত্তি (each property: ধরন, খতিয়ান, দাগ CS/RS, হোল্ডিং, পরিমাণ, অংশ, শরিক; document thumbnails that open a zoomable viewer), জরুরি যোগাযোগ ও নমিনি, পেমেন্ট (ভর্তি ফি, চাঁদা, মাধ্যম, রসিদ/TrxID, a receipt image), স্বাক্ষর (signature image).
- Right column: "যাচাই তালিকা" checklist (ছবি স্পষ্ট, এনআইডি মিলেছে, দলিল আছে, পেমেন্ট মিলেছে), "পর্যালোচনার ইতিহাস" timeline, and an internal note box.

(C) DIALOGS
- "সংশোধনের জন্য ফেরত": "কারণ বেছে নিন বা লিখুন" with canned reason chips (ছবি অস্পষ্ট · দাগ নম্বর মিলছে না · পেমেন্ট পাওয়া যায়নি · কাগজপত্র অসম্পূর্ণ), a textarea, and a checklist of the sections the applicant must fix; the confirm button stays disabled until a reason is given.
- "অনুমোদন করুন": a summary saying "অনুমোদন করলে সদস্য আইডি KAM-2026-0043 তৈরি হবে এবং লগইন তথ্য পাঠানো হবে"; buttons "নিশ্চিত করুন" / "বাতিল".

RESPONSIVE: desktop 1280px: queue table; detail in 2 columns (8/4). Mobile 390px: the queue becomes cards; detail is single column with the actions in a sticky bottom bar; dialogs become full-height sheets.
```

*English variant:* "Switch all text to English: Applications, New registrations, Membership applications, Under review, Returned for correction, Approved, Oldest first, Name, Mobile, Submitted, Properties, Dag needed, Status, Return for correction, Approve, Personal information, Address, Property, Emergency contact & nominee, Payment, Signature, Verification checklist, Review history, Choose or write a reason, Photo unclear, Dag number doesn't match, Payment not found, Documents incomplete, Approving will create member ID KAM-2026-0043 and send login details, Confirm, Cancel."

### 13. Payment verification queue

```text
Design the admin PAYMENT VERIFICATION screen for a Bangladeshi residential society console. Members submit payments made by bKash/Nagad/Rocket/bank/cash with a transaction ID (TrxID) and a screenshot, and the finance admin checks each one against the society's account statement and approves or rejects it (a reason is required). Generate 2 screens: (A) the queue with bulk selection and (B) the detail drawer with the proof viewer.

STYLE: warm cream page #FAF8F1; white cards, border #E2DBC5, radius 16px; primary emerald #1F3D2A (tint #E5EDE1); gold #A9791E; red #9C3A2C. Font Hind Siliguri, body 16px, amounts tabular. Bangla digits, ৳ before amounts. Same admin shell ("পেমেন্ট যাচাই" active, badge ৭).

(A) QUEUE "পেমেন্ট যাচাই"
- Tabs "কিস্তি (৫) | খরচের ভাগ (২)".
- Filters: status chips (যাচাই বাকি · গৃহীত · বাতিল), method chips (বিকাশ · নগদ · রকেট · ব্যাংক · নগদ টাকা), search "নাম / মোবাইল / সদস্য আইডি / TrxID".
- Table rows with a checkbox: সদস্য (name + ID), বিবরণ ("অক্টোবর–নভেম্বর ২০২৬ চাঁদা"), পরিমাণ ৳, মাধ্যম (logo chip), TrxID (monospace, with a copy icon), পরিশোধের তারিখ, জমার তারিখ, a proof thumbnail, and an inline warning chip "একই TrxID আগে ব্যবহৃত" (red) on one row.
- When rows are selected, a sticky bulk action bar appears: "৩টি নির্বাচিত · মোট ৳ ১,৮০০" + "নির্বাচিতগুলো গ্রহণ করুন" + "বাছাই মুছুন".

(B) DETAIL DRAWER (right side, 480px)
- A large proof image viewer with zoom and rotate, plus "নতুন ট্যাবে খুলুন".
- Key facts in large type: amount, method, TrxID, sender number, payment date, member name/ID.
- "মিলিয়ে দেখুন" checklist: পরিমাণ মিলেছে · TrxID স্টেটমেন্টে আছে · তারিখ ঠিক আছে.
- Items being paid (list of months/shares).
- Actions: "গ্রহণ করুন" (primary) and "বাতিল করুন" (red outline). Reject opens a reason picker "কারণ বেছে নিন বা লিখুন" (TrxID মিলছে না · পরিমাণ কম · স্ক্রিনশট অস্পষ্ট · অন্য কারণ) that is required.
- Empty queue state: "যাচাই করার মতো কোনো পেমেন্ট নেই".

RESPONSIVE: desktop 1280px: table + drawer. Mobile 390px: card list with a checkbox on each card, the drawer becomes a full screen, and the bulk bar sits fixed at the bottom.
```

*English variant:* "Switch all text to English: Payment verification, Installments, Cost shares, Pending, Accepted, Rejected, Member, Description, Amount, Method, Payment date, Submitted on, Same TrxID used before, 3 selected · total ৳1,800, Accept selected, Clear selection, Open in new tab, Check against statement, Amount matches, TrxID found in statement, Date is correct, Accept, Reject, Choose or write a reason, Nothing to verify."

### 14. Members list + finance overview

```text
Design 2 admin screens for a Bangladeshi residential society console: (A) "সদস্য তালিকা" (members list with a member quick-view drawer) and (B) "আর্থিক ব্যবস্থাপনা" (finance overview where admins also record a payment on a member's behalf).

STYLE: warm cream page #FAF8F1; white cards, border #E2DBC5, radius 16px; primary emerald #1F3D2A (tint #E5EDE1); gold #A9791E; red #9C3A2C. Font Hind Siliguri, body 16px, numbers tabular. Bangla digits, ৳ before amounts. Same admin shell.

(A) MEMBERS LIST
- Header: title "সদস্য তালিকা", total "মোট ৩১২ জন", button "CSV ডাউনলোড".
- Search "নাম / মোবাইল / সদস্য আইডি"; filter chips: অবস্থা (সক্রিয় · স্থগিত · অপেক্ষমাণ), বকেয়া আছে, দাগ দরকার.
- Table: photo, সদস্য আইডি, নাম, মোবাইল (tap to call), সম্পত্তি, বকেয়া ৳ (red if > 0), অবস্থা chip, যোগদানের তারিখ; sticky header; pagination "১–২০ / ৩১২".
- Clicking a row opens a right drawer: photo, name, ID, contacts, properties summary, dues summary with the last 6 months as small paid/due dots, and buttons "পূর্ণ প্রোফাইল", "পেমেন্ট রেকর্ড করুন".

(B) FINANCE OVERVIEW "আর্থিক ব্যবস্থাপনা"
- Period select "নভেম্বর ২০২৬".
- KPI cards: এই মাসে আদায় ৳ ৫২,৪০০ · মোট বকেয়া ৳ ১৮,৬০০ · যাচাই বাকি ৳ ৩,২০০ (gold, links to payment verification) · আদায়ের হার ৭৪%.
- Chart: monthly collection for the last 12 months (emerald bars) with a dues line (red).
- "সর্বোচ্চ বকেয়া" list: members with the largest dues, each with a "মনে করিয়ে দিন" button. Do not invent channels; it just opens their phone number.
- Card "পেমেন্ট রেকর্ড করুন" form: সদস্য (searchable member picker), কিসের জন্য (installment months as checkboxes), পরিমাণ, মাধ্যম, রসিদ নম্বর/TrxID, তারিখ, নোট, and the button "রেকর্ড করুন".
- Recent transactions table: তারিখ, সদস্য, বিবরণ, পরিমাণ, মাধ্যম, যিনি রেকর্ড করেছেন.

RESPONSIVE: desktop 1280px: KPIs in 4 columns, chart full width, then the record form and the top-dues list side by side. Mobile 390px: KPIs 2×2, the chart scrolls horizontally, tables become cards, and the drawer becomes a full screen.

DO NOT ADD: invoicing PDF builder, tax features, payroll.
```

*English variant:* "Switch all text to English: Members list, Total 312, Download CSV, Status, Active, Suspended, Pending, Has dues, Dag needed, Member ID, Name, Mobile, Properties, Due, Joined, Full profile, Record payment, Finance management, Collected this month, Total dues, Pending verification, Collection rate, Highest dues, Remind, Member, For, Amount, Method, Receipt no./TrxID, Date, Note, Record, Recent transactions, Recorded by."

### 15. Roles & permissions + audit log

```text
Design 2 admin screens for a Bangladeshi residential society console: (A) "ভূমিকা ও অনুমতি" (roles and permissions, super-admin only) and (B) "অডিট লগ" (audit log: who changed what). Permissions are keys shaped like resource.action (e.g. member.manage, approve_membership, manage_finance, manage_notices). Roles: সুপার অ্যাডমিন (holds everything, locked), কার্যনির্বাহী কমিটি, প্রশাসক, plus custom roles. A single admin can get a one-off extra grant or an explicit revoke on top of their role.

STYLE: warm cream page #FAF8F1; white cards, border #E2DBC5, radius 16px; primary emerald #1F3D2A (tint #E5EDE1); gold #A9791E; red #9C3A2C. Font Hind Siliguri, body 16px; permission keys in monospace. Bangla digits. Same admin shell ("সেটিংস" group).

(A) ROLES & PERMISSIONS
- Subtitle "কে কী করতে পারে তা ঠিক করুন".
- Left list of roles with member counts (সুপার অ্যাডমিন ২ with a lock icon, কার্যনির্বাহী কমিটি ৯, প্রশাসক ৪), plus "+ নতুন ভূমিকা".
- Right panel for the selected role: name, description, and permissions grouped by resource in collapsible groups (সদস্য, আবেদন, টাকা-পয়সা, নোটিশ ও অনুষ্ঠান, অভিযোগ, নির্বাচন, সেটিংস). Each row has a plain Bangla description ("সদস্যপদ অনুমোদন করতে পারবেন"), the key in small monospace ("approve_membership") and a toggle. There is a group-level "সব চালু" toggle.
- A tab "ব্যক্তিগত ব্যতিক্রম": pick an admin; each permission shows "ভূমিকা থেকে" / "অতিরিক্ত অনুমতি" (emerald) / "বাতিল করা হয়েছে" (red).
- A sticky save bar appears when something changes: "৩টি পরিবর্তন সংরক্ষণ হয়নি" + "সংরক্ষণ করুন" / "বাতিল". A confirm dialog lists the changes.

(B) AUDIT LOG "অডিট লগ"
- Subtitle "কে কী বদলেছে তার খাতা".
- Filters: date range, ব্যক্তি (admin picker), কাজের ধরন (e.g. সদস্যপদ অনুমোদন, পেমেন্ট গ্রহণ, অনুমতি পরিবর্তন, হেল্পলাইন পরিবর্তন), search.
- Timeline/table: time, admin name, action in plain Bangla ("রফিকুল ইসলামের আবেদন অনুমোদন করেছেন"), target link, and an expand row that shows a before/after diff (old value struck through in red, new value in emerald).
- Read-only; button "CSV ডাউনলোড".

RESPONSIVE: desktop 1280px: 2-pane layout for roles; full-width table for the log. Mobile 390px: the role list becomes a select at the top, permission groups become accordions, and the log becomes stacked cards with an expandable diff.
```

*English variant:* "Switch all text to English: Roles & permissions, Decide who can do what, Super admin, Executive committee, Administrator, New role, Members, Applications, Money, Notices & events, Complaints, Elections, Settings, Turn all on, Individual exceptions, From role, Extra grant, Revoked, 3 unsaved changes, Save, Cancel, Audit log, A record of who changed what, Person, Action type, Download CSV."

---

## Follow-up edits (send one at a time after a screen is generated)

| Goal | Follow-up prompt |
|---|---|
| Mobile version | `Now create the mobile (390px wide) version of this exact screen. Keep all content, use the bottom navigation bar, single column, sticky primary action at the bottom.` |
| Tablet version | `Create the tablet (768px) version of this screen: 2-column card grid, collapsed icon sidebar.` |
| Dark theme | `Create the dark theme version: background #10140D, surfaces #181D14, borders #2C3324, primary #8FC397, gold #DDBB68, error #E2917E, text #EEF0E5. Keep contrast WCAG AA.` |
| Bigger, easier | `Make it easier for older users: body text 18px, buttons 56px tall, more spacing between cards, fewer words per line.` |
| Less clutter | `Simplify: remove secondary links, keep one primary action per card, increase white space.` |
| Fix Bangla font | `Use the Google font "Hind Siliguri" for all text, including headings and numbers. Use Bangla digits (০-৯).` |
| Consistency | `Match the exact header, sidebar/bottom bar, card style and colors used in the design system screen of this project.` |
| States | `Add the loading (skeleton), empty and error-with-retry states of this screen as small frames beside it.` |
| Remove inventions | `Remove anything not in my original prompt (extra fields, charts, buttons, sections). Keep only what I listed.` |
| English | Use the *English variant* line under each prompt. |

## Review checklist (before accepting a Stitch design)

- [ ] Only the fields and actions listed in the prompt; nothing invented.
- [ ] Bangla text uses Hind Siliguri, Bangla digits, and ৳ before amounts.
- [ ] Every button and input is at least 48px tall, labels sit above inputs, and icons have text.
- [ ] Mobile has the 5-item bottom bar with labels; desktop has the sidebar.
- [ ] Loading, empty and error states exist for data screens.
- [ ] Contrast is readable in both light and dark themes.
- [ ] Rejection and correction flows require a reason (audit rule).
- [ ] No real member data was pasted into Stitch.

## After Stitch: handing designs to development

Stitch output is a visual reference. To build it:
1. Export each approved screen to Figma (Copy to Figma) and name the frames by route
   (`/dashboard`, `/payments`, `/my-land`, …).
2. Map new colors, radius and spacing to `frontend/src/styles/_tokens.scss`, changing the
   tokens rather than hard-coding values.
3. Every visible string must become a key in `frontend/public/i18n/bn.json` and `en.json`.
4. Check the screen against its contract (`docs/batch1`–`batch7`) before coding; the
   backend response shapes are frozen.
5. Port to Flutter (`mobile/`) only after the Angular version ships (Angular is the
   source of truth).
