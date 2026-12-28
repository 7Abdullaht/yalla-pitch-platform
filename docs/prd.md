# Product Requirements Document (PRD)

## Booking Playground — Football Pitch Booking Platform

**Version:** 1.0 (MVP) · **Date:** December 19, 2026 (updated December 27, 2026) · History: `git log docs/prd.md`
**Status:** Approved for MVP. Decisions in §10 marked **Open** are decided later and do not block development.
**Companion:** `docs/technical-design.md` holds all technology, data, and API decisions.

Each rule has an ID (e.g. `BKG-01`). Tests and code comments cite these IDs; there is no separate acceptance-criteria list.

---

## 1. Problem

Football players in Yemen book pitches by phone call, WhatsApp, or by showing up. They cannot see which hours are free, what each hour costs, or compare facilities. Supervisors track bookings by hand, which leads to forgotten bookings, double bookings, and idle hours nobody knows are available.

**Evidence:** not yet validated; no interviews are planned before launch (D-18). Assumptions A1–A4 (§9) stay as known risks.

**Market:** launch in Hadramawt; the v1.0 market is South Yemen. Expansion to other regions of Yemen is a data change (PROF-02), not a code change. Operating outside Yemen is out of scope.

---

## 2. Goals and Success Metrics

Baseline is zero. Targets are measured over the first 90 days after launch in the launch governorate (Hadramawt).

| ID | Goal | Metric | Target (D-5) |
| :--- | :--- | :--- | :--- |
| G1 | Facilities run their schedule on the platform | Approved, active facilities with at least one booking in the last 14 days | ≥ 10 |
| G2 | Players book through the app instead of calling | Share of bookings at live facilities created by customers in the app | ≥ 30% |
| G3 | Supervisors can trust the schedule | Confirmed overlapping bookings on the same pitch | 0 |
| G4 | Payments are confirmed in time | Share of Pending payment bookings that end as Time expired | ≤ 10% |

---

## 3. Users and Glossary

| Role | Client | Description |
| :--- | :--- | :--- |
| **Customer** (العميل) | Customer mobile app (Android first) | Searches facilities, books pitches, manages own bookings, rates facilities. |
| **Pitch Supervisor** (مشرف الملعب) | Supervisor web app (PWA); Android app after launch (D-13) | Provisioned by the platform. Runs one or more facilities: pitches, schedules, prices, downtime, walk-ins, cancellations, payment confirmation. Each facility has exactly one supervisor account, which the owner and staff share in v1.0. |
| **Platform Administrator** (مشرف المنصة) | Internal tooling (scripts) in v1.0 | Provisions supervisors, reviews facilities, suspends users, resolves disputes. |

| Term | Arabic | Meaning |
| :--- | :--- | :--- |
| Facility | المنشأة | A venue at one address with one or more pitches. |
| Pitch | الملعب | A single bookable field inside a facility. |
| Period | الفترة | A daily time range in which a pitch is open, with its price per hour. |
| Downtime block | إيقاف / صيانة | A time range in which a facility or pitch cannot be booked. |
| Booking | الحجز | A reservation of one pitch for one of its durations (walk-ins: BKG-03). |
| Country | الدولة | The country containing operational city search hubs; Yemen only in MVP (PROF-02). |
| City | المدينة | An operational search hub, not necessarily an administrative municipality; may group surrounding settlements (PROF-02). |
| Area | المنطقة / الحي | A neighborhood, locality, or nearby settlement assigned to a single city search hub (PROF-02). |

---

## 4. Scope

**v1.0 (MVP):** Customer app (Android); Supervisor web app (PWA, phone and desktop browsers); platform actions through internal scripts; Arabic and English interface; push notifications (§5.12); everything in §5. Free for customers and supervisors; a revenue model is decided from v1.0 data, about 6–8 months after launch (D-19). Supervisor screens are built alongside each backend step.

Payment by transfer to the owner's own wallet or exchange account is part of v1.0 (§5.13). The platform never holds or moves money.

**Planned for v1.x:** iOS customer app; Admin dashboard UI.

**Later, out of v1.0 scope:** automatic payment confirmation through provider merchant services (e.g. Al-Kuraimi e-payment, Floosak), with each facility's own merchant agreement; refund terms (PAY-06).

**v1.x candidates, decided from v1.0 data (D-12):** special-day schedules (e.g. Thursday and Friday prices), weekly recurring downtime (e.g. Friday prayer), date-ranged schedules (e.g. Ramadan), booking restriction after repeated late cancellations, per-person staff names on a shared supervisor account, multiple staff accounts per facility, automatic anonymization of removed supervisors.

**Out of scope:** separate Owner role, per-user permissions; promotional, holiday, or dynamic pricing; text reviews; sports other than football; rescheduling (cancel and rebook instead); operation outside Yemen (other currencies, time zones, phone codes).

---

## 5. Requirements

### 5.0 Core journeys

1. **Customer finds and books:** opens the app without an account, filters by city and optionally by area, opens a facility, picks a pitch, date, and duration, picks an Available start time, registers or logs in, pays a deposit or the full price by transfer (§5.13), and sees the booking as Pending payment, then Confirmed once the supervisor accepts.
2. **Customer cancels:** opens My bookings, cancels an upcoming app booking before it starts; the supervisor is notified.
3. **Supervisor onboards:** receives an account from the platform, logs in, sets a new password, creates a facility with its location, contact phone, photos, amenities, pitches, durations, and periods, and submits it; the platform approves or rejects it.
4. **Supervisor runs the day:** sees the day's bookings, enters walk-ins (including a group that arrives now), cancels with a reason, confirms payments, and adds downtime, deciding for each overlapping booking whether to cancel or keep it.
5. **Supervisor confirms payment:** gets a notification, checks the transfer in the provider's app, and accepts or rejects it before the hold ends (PAY-04).
6. **Customer is reminded and rates:** gets a reminder 2 hours before start, plays, and later rates the facility.

### 5.1 Accounts and Authentication

* **AUTH-01 — Customer registration:** Full name, phone, and password are required; email is optional and is not used to log in. Phones are stored in international format (e.g. `+9677XXXXXXXX`). A new registration is *Pending verification* and cannot log in until the phone is verified.
* **AUTH-02 — Pending registrations do not reserve a number:** Registering again with a pending number replaces the pending details and sends a new code. Pending registrations not verified within 24 hours are removed. A number that belongs to a verified customer account is refused with a prompt to log in or reset the password.
* **AUTH-03 — Verification code:** 6 digits, sent by WhatsApp, valid for 5 minutes. At most 3 codes per phone per 15 minutes. A code is invalidated after 5 wrong attempts.
* **AUTH-04 — Uniqueness:** A phone belongs to at most one verified customer account and at most one supervisor account; the same person may hold both, as separate accounts. An email, when given, belongs to at most one account.
* **AUTH-05 — Login per app:** Customer app: phone + password, Customer accounts only. Supervisor app: phone + password, Supervisor accounts only. The server authorizes every action by role, whatever the app.
* **AUTH-06 — Supervisor accounts:** Created by the platform as Active with a temporary password. Until the supervisor sets a new password, they can do nothing else.
* **AUTH-07 — Password reset:** Customers and supervisors reset a forgotten password with a code sent to their phone by WhatsApp. A successful reset ends all other sessions.
* **AUTH-08 — Account statuses:** Pending verification, Active, Inactive, Suspended. Inactive or Suspended ends all sessions immediately and blocks login.
* **AUTH-09 — Customer account deletion:** After confirming in the app: upcoming bookings are cancelled, personal data is removed, past bookings and their payment records (amount, provider, reference) are kept without personal data, and the phone becomes free for a new registration.
* **AUTH-10 — Login lockout:** Wrong passwords in a row on one account lock its login: the 3rd for 1 minute, the 4th for 5 minutes, the 5th and each later one for 30 minutes. While locked, even the right password is refused with the wait time. A successful login, or a successful password reset (AUTH-07), resets the count and ends the lock.

### 5.2 Profile and Geography

* **PROF-01 — Customer profile:** Edit name, email, city, and avatar; remove the avatar.
* **PROF-02 — Geography:** The catalog is Country → City → Area, without a governorate grouping. Yemen (`YE`) is the only supported country in MVP. A city is an operational search hub: it may include nearby settlements as areas rather than follow official administrative boundaries. Examples: Seiyun may group Shibam and Al Ghurfah; Mukalla may group Fuwah and Al Dis. The full operational catalog is curated by the platform. Customers choose an active city and optionally an active area within it. Areas are exposed only under active cities. At launch, coverage targets remain the South Yemen regions: Aden, Lahij, Abyan, Al Dhale, Shabwa, Hadramawt (e.g. Mukalla, Seiyun), Al Mahrah, and Socotra. The platform activates more cities and areas without an app release; neither is editable in the apps. The country catalog does not enable international operation.

### 5.3 Discovery

* **DISC-01 — Listing:** Customers see only facilities that are Approved and Active, have every required detail (FAC-01), belong to an active area in an active city (PROF-02), and whose supervisor has an active transfer account (PAY-01). Browsing needs no account; booking does.
* **DISC-02 — Location:** Browsing and search work without location permission. With permission, default sort is Nearest. Without it, default sort is Rating (newest as tie-breaker), filtered to the profile city if set; the location prompt appears only when the customer taps Nearest.
* **DISC-03 — Filters and sorting:** City filter, with an optional area filter scoped to that city. Without an area selection, search covers all active areas of the selected city. Price filter: a facility matches if any active pitch has a period whose price per hour is in range. Sort by Rating (rating count as tie-breaker), Newest, or Nearest.

### 5.4 Facilities

* **FAC-01 — Details:** Name, description, area (which determines its city and country), address, map location (opens in Google Maps), and contact phone are required. Customers see the contact phone with call and WhatsApp buttons. Up to 10 ordered images (the first is the thumbnail), amenities, pitches.
* **FAC-02 — Amenities:** Fixed list, shown as a list on the facility page: مواقف سيارات، إنارة ليلية، غرف تبديل ملابس، دورات مياه، مصلى، كافتيريا / مياه، مدرجات / جلسات، توفر كرات وصدريات. Photos of amenities go in the facility images (FAC-01).
* **FAC-03 — Ownership and naming:** Each facility belongs to one supervisor; a supervisor may run several and cannot reuse a facility name.
* **FAC-04 — Review:** New facilities start Pending; a supervisor may submit a facility in any state of completeness; the required details (FAC-01) are needed to be listed, so the platform rejects an incomplete facility with a reason. The platform approves or rejects; a rejection needs a reason shown to the supervisor. Editing and resubmitting a Rejected facility makes it Pending and clears the reason. Edits to an Approved facility apply immediately without re-review.
* **FAC-05 — Activation:** A supervisor can deactivate and reactivate their own facility, except one the platform deactivated, which only the platform can reactivate. Deactivation stops new bookings and never cancels existing ones. A facility with booking history cannot be deleted, only deactivated.

### 5.5 Pitches

* **PIT-01 — Types:** A facility has one or more pitches, possibly of the same type: خماسي (5v5), سباعي (7v7), تساعي (9v9), دولي (11v11).
* **PIT-02 — Attributes and activation:** Name required, description optional, and up to 10 photos of the pitch. Deactivating a pitch stops new bookings and keeps existing ones; it can be reactivated any time. A pitch with booking history cannot be deleted.

### 5.6 Periods and Pricing

* **PRC-01 — Periods:** Each pitch has one or more periods, as many as the supervisor needs, each with a start time, an end time, and a price per hour in multiples of 100 rials (e.g. 6,000 or 6,100). Boundaries are on a 30-minute grid. Time between periods is closed. A period whose end is at or before its start ends the next day and belongs to the day it starts. Periods of one pitch cannot overlap; touching is allowed. Because periods repeat daily, a period that ends after midnight counts against the early hours: 18:00–02:00 with 08:00–12:00 is valid; 18:00–02:00 with 01:00–08:00 is not.
* **PRC-02 — Daily schedule:** A pitch's periods repeat every day. "Apply to all pitches" copies one pitch's periods, with their prices, to the facility's other pitches once, when the supervisor applies it, replacing their periods (each pitch's SCH-03 preview is shown first; durations are not copied); after that, each pitch's periods and prices are edited on their own.
* **PRC-03 — Durations:** Each pitch offers one or more booking durations from 60, 90, and 120 minutes, chosen by the supervisor.
* **PRC-04 — Price:** A booking may run across touching periods, even with different prices per hour; each part is priced at its own period's price per hour, and the booking's price is the sum of the parts; because prices per hour are multiples of 100, every 30-minute part is a multiple of 50 and no rounding is needed (GEN-02). A booking never crosses closed time. A price of 0 is allowed. The price is fixed at creation and never changes. Customers see the total only.

### 5.7 Availability and Downtime

* **SCH-01 — Availability:** Start times are every 30 minutes, at :00 and :30. A start time is bookable for a chosen duration only if the pitch offers that duration (PRC-03), the whole booking is inside open periods (PRC-04), it is outside downtime (SCH-02), and it overlaps no active booking (Pending payment or Confirmed). Customers see each start time as Available, Booked (inside an active booking), or Closed (past, outside periods, or downtime); only Available can be selected. Start times where the chosen duration does not fit are hidden from customers and shown to the supervisor.
* **SCH-02 — Downtime blocks:** A supervisor blocks a whole facility or one pitch, once (a date-time range) or daily (a time range every day until removed; end at or before start means the next day). Any overlap, including partial, makes a request unavailable. Reasons: Maintenance or Closed/Other, visible to the supervisor only; customers see blocked time as Closed (SCH-01). Internal notes are never shown to customers. Before saving a block, the supervisor sees the upcoming confirmed bookings it overlaps and, for each, cancels it (with a BKG-05 reason; the customer is notified, NOT-01) or keeps it.
* **SCH-03 — Schedule changes:** Editing periods, prices, or durations never cancels or reprices existing bookings. Before saving periods or prices, the supervisor sees upcoming confirmed bookings that would fall outside the new hours, and can cancel them (with reason) or keep them.

### 5.8 Bookings

* **BKG-01 — Booking rules:** Duration is one the pitch offers (PRC-03; walk-ins: BKG-03), starting on the 30-minute grid and, for app bookings, at least 1 hour after the request, on an operating day within today and the next 6 days (7 days in all, D-6). No booking is shorter than 60 minutes. The whole booking is inside periods (SCH-01) and outside downtime (SCH-02). Active bookings (Pending payment or Confirmed) on one pitch never overlap, even when requests arrive at the same moment: exactly one succeeds. A customer cannot hold two overlapping active app bookings. Retrying a request after a network failure never creates a second booking.
* **BKG-02 — Active booking limit:** A customer holds at most **2** upcoming active app bookings (Pending payment or Confirmed), of which at most **1** is Pending payment (D-6). Walk-ins linked to their phone do not count. When blocked, the app explains why.
* **BKG-03 — Walk-in bookings:** The supervisor enters pitch, start, duration, customer name (required), and phone (optional). A walk-in may last any length of at least 60 minutes on the 30-minute grid and is not limited to the pitch's durations (PRC-03); it never crosses closed time. A walk-in may start in the current 30-minute slot (the one containing now, e.g. 17:30 at 17:40) or later, never earlier. If the phone matches an Active customer, the booking appears read-only in that customer's app and they cannot cancel it. Otherwise no account is linked or created.
* **BKG-04 — Viewing bookings:** Customers see their own; supervisors see all bookings for their facilities. Each shows a reference code (e.g. `BKG-20261107-A8F3`), facility, pitch, start, end, duration, price, source (App or Walk-in), status, and cancellation reason if cancelled.
* **BKG-05 — Cancellation:** Customer: any time before start; less than 6 hours before start is recorded as a *late cancellation*, with no automatic consequence in v1.0 (D-12). Supervisor: any time before start, with a required reason the customer sees: Customer request, Maintenance, Weather, Facility closed, Other. Platform: any time before the booking ends, with a reason the customer sees. Cancelled time is bookable immediately.
* **BKG-06 — Statuses:** Pending payment (app bookings only, PAY-03), Confirmed, Cancelled, Completed. A Confirmed booking becomes Completed when its end passes. No-shows are not tracked: the deposit or full payment protects the facility (D-12).

### 5.9 Ratings

* **RAT-01 — Ratings:** 1–5 stars, no text, only after at least one Completed booking at that facility (Cancelled does not count). One rating per customer per facility; rating again replaces it. Average and count update immediately.

### 5.10 Platform Administration

* **ADM-01 — Capabilities (internal scripts in v1.0, run by the platform team):** create supervisors; approve or reject facilities; suspend and reactivate users; deactivate and reactivate facilities; view all bookings and force-cancel one before it ends; view payment records to resolve disputes; add payment providers (PAY-01); activate cities and areas (PROF-02). The platform does not edit supervisors' content (facilities, pitches, prices, schedules) in v1.0: it rejects or deactivates, and the supervisor edits.
* **ADM-02 — Supervisor removal:** Deactivating a supervisor for removal deactivates all their facilities; existing bookings stay valid unless the platform cancels them. The platform can restore the supervisor within 30 days. After that, the platform team removes their personal data through internal tooling (no automatic job in v1.0, D-12); phone and email become free, and their transfer accounts (PAY-01) are deleted; facilities, pitches, and booking history are kept.

### 5.11 General

* **GEN-01 — Time:** All user-facing dates and times, and every business day and hour, are in Yemen time (Asia/Aden, UTC+3).
* **GEN-02 — Currency:** All prices are in whole Yemeni Rials (YER), without fractions.
* **GEN-03 — Tenant isolation:** A supervisor cannot read or change any data of a facility they do not run.
* **GEN-04 — Language:** Both apps are in Arabic and English. The default follows the device language; the user can switch in settings. Fixed lists (countries, cities, areas, amenities, pitch types, reasons) are translated; text entered by supervisors is shown as written. All numbers (prices, times, dates, phones, references) are shown in Western digits (0–9) in both languages; Arabic-Indic digits (٠–٩) typed by users are accepted and converted.
* **GEN-05 — Images:** Uploaded images are compressed for mobile viewing. A facility or pitch without images shows a default placeholder.

### 5.12 Notifications

* **NOT-01 — Customer notifications:** Push notifications, delivered with the app closed or open: payment accepted; payment rejected (with the reason); payment hold expired; a booking the supervisor or platform cancelled (with the reason); a reminder 2 hours before start.
* **NOT-02 — Supervisor notifications:** Delivered with the app closed or open: a new booking awaiting payment confirmation, a reminder 30 minutes before its hold ends, and a customer cancellation at one of their facilities.
* **NOT-03 — Notification list:** Each app has a list of past notifications with read and unread state. A missed notification never changes a booking: the booking's state in the app is the truth.
* **NOT-04 — Supervisor setup:** On first login the supervisor app guides installing it on the home screen and allowing notifications, and offers a test notification. While notifications are off, the app shows a warning.

### 5.13 Payment

* **PAY-01 — Owner accounts:** Transfer accounts belong to the owner, which in v1.0 is the supervisor account (D-7). The supervisor adds one or more accounts once: provider (fixed list: Al-Kuraimi, Al-Amqi, Al-Qutaibi; the platform adds providers without an app release), account number or recipient name, and an active flag. All of the supervisor's facilities use them. Customers can book a facility only while its supervisor has at least one active account. When a separate Owner role arrives, the accounts move to the owner.
* **PAY-02 — Paying:** After choosing a start time, the customer picks one of the owner's active accounts, then **Deposit** (30% of the price, rounded up to the next 100 rials and never more than the price, D-6) or **Full price**. The app shows the account and the exact amount, each with a copy button. The customer transfers outside the app, then enters the transfer reference number and the sender's name (both required); there is no receipt photo, and the supervisor matches these details against the provider's app. Arabic and Western digits are both accepted. A reference already used with the same provider on another booking is refused.
* **PAY-03 — Pending payment:** When the customer taps Pay, the booking is created as *Pending payment* and holds its time like a confirmed booking, in two steps. (1) **Transfer:** the customer has **15 minutes** to transfer and submit the reference and sender name; otherwise the booking is Cancelled as *Time expired* and the time becomes bookable. (2) **Review:** once submitted, the supervisor has **2 hours** or until the booking's start, whichever comes first; otherwise the booking is Cancelled as *Time expired*, the time becomes bookable, and the customer is notified (NOT-01). The supervisor sees and is notified of a booking only after step 1.
* **PAY-04 — Supervisor review:** The supervisor sees pending bookings with a countdown to the end of each hold: customer name, date, pitch, start and end, price, amount due (deposit or full), provider, reference, and sender name. **Accept** makes the booking Confirmed. **Reject** cancels it with a reason the customer sees: Transfer not received, Amount mismatch, Duplicate or invalid reference, or Other; the supervisor may add a free-text note, required for Other.
* **PAY-05 — Payment record:** Each app booking shows the amount paid, the amount due at the pitch, the provider, and the reference, to the customer and the supervisor. The supervisor can mark the remaining amount as received. Walk-ins are paid at the pitch and have no payment record in v1.0.
* **PAY-06 — Refunds:** Refunds happen directly between the facility and the customer, outside the app. The refund terms for cancellations are decided later (D-22).
---

## 6. Permissions

| Action | Customer | Supervisor | Platform |
| :--- | :--- | :--- | :--- |
| Browse facilities and availability | Yes (no account needed) | — | — |
| Register and verify phone | Yes | — | — |
| Create supervisor account | — | — | Yes |
| Create / edit / submit facility | — | Own | — |
| Approve / reject facility | — | — | Yes |
| Deactivate / reactivate facility | — | Own (unless platform-deactivated) | Any |
| Add / edit / deactivate pitch | — | Own facilities | — |
| Manage periods, prices, durations, downtime | — | Own facilities | — |
| Book in app | Yes | — | — |
| Walk-in booking | — | Own facilities | — |
| Manage transfer accounts | — | Own (shared by all own facilities) | — |
| Accept / reject a payment | — | Own facilities | — |
| Cancel booking | Own app bookings, before start | Own facilities, before start | Any, before end |
| Rate facility | After a Completed booking (RAT-01) | — | — |
| Suspend / reactivate users | — | — | Yes |
| View payment records; add providers; activate cities and areas | — | — | Yes |

---

## 7. Non-Functional Requirements

* **Language:** Arabic (right-to-left) and English (GEN-04).
* **Reliability:** 99.5% monthly availability; zero double bookings (G3).
* **Responsiveness:** creating a booking (Pending payment) within 3 seconds for 95% of attempts on a typical mobile connection.
* **Connectivity:** both apps need a connection; without one they say so and never show a booking as confirmed before the server does. Images are compressed for slow connections (GEN-05).
* **Privacy:** a customer's phone is visible only to the supervisor of a facility where they hold a booking, and only on that booking; the same holds for the sender name on a payment. Deleted accounts keep no personal data.
* **Backups:** the database is backed up daily, and a restore is tested before launch.
* **Security:** passwords are never visible to anyone, including the platform. Sessions end on suspension, deactivation, or password reset.

---

## 8. Edge Cases

| Situation | Expected outcome |
| :--- | :--- |
| Two customers book overlapping times on one pitch at once | One succeeds; the other sees "This time was just booked" and refreshed availability. |
| Network drops after tapping Book | Retrying never creates two bookings; the app shows the real result. |
| Facility or pitch deactivated, or schedule or downtime changed, while a customer is viewing it | The server checks the current state at booking time; a refusal shows a clear message and refreshed availability. |
| Verification code not received | A new code within the send limit; the app shows when the next one can be requested. |
| Supervisor cancels a customer's booking | The customer gets a push notification with the reason (NOT-01) and sees Cancelled in the app. |
| A group arrives at 17:40 without a booking | The supervisor enters a walk-in from 17:30 (BKG-03); the pitch is not offered in the app meanwhile. |
| Downtime is added over a confirmed booking | The supervisor decides to cancel or keep it before saving (SCH-02). |
| The supervisor does not answer a pending payment | The hold ends after 2 hours or at the start, the booking is Cancelled as Time expired, and the customer is notified (PAY-03). |
| A customer enters a reference used on another booking | The app refuses it (PAY-02). |

---

## 9. Assumptions and Risks

| ID | Assumption | Fails if | Cheapest test | Kill / change criterion |
| :--- | :--- | :--- | :--- | :--- |
| A1 | Supervisors will enter phone and WhatsApp bookings as walk-ins. | They keep a parallel notebook, causing double bookings. | Watch walk-in entry in the first weeks after launch. | Few walk-ins entered → simplify walk-in entry. |
| A2 | Prepayment (deposit or full) makes customers show up. | Facilities report frequent absences despite payment. | Supervisor feedback after launch. | Frequent → add no-show tracking and restrictions (D-12). |
| A5 | Supervisors confirm transfers within the 2-hour hold. | Many holds expire unanswered, or customers abandon at payment. | Expired and rejected holds after launch (PAY-03, PAY-04). | Many expired → shorten the hold, add reminders, or bring automatic confirmation forward. |
| A3 | Players struggle to find free hours. | Players are satisfied calling their usual facility. | App bookings share (G2) after launch. | Low share → reposition around supervisor tooling first. |
| A4 | WhatsApp verification codes reach customers reliably. | Delivery below 90%, or many customers lack WhatsApp. | Send test codes before launch. | Below 90% → add SMS as a fallback. |

---

## 10. Decisions Log

| ID | Topic | Decision | State |
| :--- | :--- | :--- | :--- |
| D-1 | Customer cancellation | Allowed until start; under 6 h is recorded as a late cancellation. Refund terms: D-22. | Decided (2026-12-19) |
| D-2 | Verification channel | WhatsApp only; SMS fallback only if A4 fails. | Decided (2026-12-19) |
| D-3 | Interface language | Arabic and English; default follows the device (GEN-04). | Decided (2026-12-19) |
| D-4 | Supervisor ↔ facility | One supervisor account per facility, shared by owner and staff; a supervisor may run several facilities. | Decided (2026-12-19) |
| D-5 | Success metric targets | As in §2. | Decided (2026-12-19) |
| D-6 | Limits | 2 active app bookings (at most 1 Pending payment); 15-minute transfer step then 2-hour review hold; 30% deposit; app bookings start at least 1 hour ahead; 7-day booking horizon; late cancellation 6 h; pending registration expiry 24 h. Adjustable without a product change. | Decided (2026-12-19) |
| D-7 | Roles | Owner and Staff merged into Pitch Supervisor. | Decided |
| D-8 | Clients | Customer Flutter app, Android first (iOS later); Supervisor web app (PWA) first; Admin dashboard in v1.x. | Decided (2026-12-19) |
| D-9 | Payment and notifications | Push notifications in v1.0 (§5.12). Manual transfer to the owner's account (one set per supervisor, shared by their facilities), deposit or full price, confirmed by the supervisor (§5.13). The platform holds no money. Automatic confirmation later. | Decided (2026-12-19) |
| D-10 | Currency and time | YER only; Yemen time (GEN-01, GEN-02). | Decided |
| D-11 | Pitch types and amenities | As in PIT-01 and FAC-02. | Decided |
| D-12 | MVP scope cut | Out of v1.0: the v1.x candidates in §4. Late cancellations are still recorded. No-shows are not tracked in v1.0, because every app booking is prepaid (deposit or full). | Decided (updated 2026-12-19) |
| D-13 | Supervisor client | One web app in v1.0 (website on desktop, installable PWA on phones), as a trial; after launch, build a supervisor Android app. | Decided (2026-12-19) |
| D-14 | Platform administration in v1.0 | Internal scripts run by the platform team (Abdullah) for ADM-01 and ADM-02. | Decided (2026-12-19) |
| D-15 | Login lockout | Progressive per-account lockout (AUTH-10). | Decided |
| D-16 | Booking time grid and durations | 30-minute grid; per-pitch durations from 60/90/120 minutes; walk-ins any length ≥ 60 minutes on the grid. | Decided |
| D-17 | Booking price | Each part of a booking is priced by its own period; a booking may cross a price change but never closed time (PRC-04). | Decided (2026-12-19) |
| D-18 | Market and validation | Launch in Hadramawt; v1.0 market is South Yemen; cities and areas activated as data (PROF-02). No pre-launch interviews. | Decided (2026-12-19) |
| D-19 | Revenue | Free for everyone in v1.0; revenue model decided from data 6–8 months after launch. | Decided (2026-12-19) |
| D-20 | Walk-in start | A walk-in may start in the current 30-minute slot (BKG-03). | Decided (2026-12-19) |
| D-21 | Facility content | Map location and contact phone required; no prerequisites to submit; up to 10 facility and 10 pitch images; amenity photos in the facility images (FAC-01, FAC-02, FAC-04, PIT-02). | Decided (2026-12-19) |
| D-22 | Refund terms | Refunds are direct between facility and customer (PAY-06); the terms, including late-booking cases, are decided later. | **Open** |
| D-23 | Operational geography | Country → City search hub → Area; no governorate grouping. Yemen only in MVP; optional area filter, required facility area (PROF-02, DISC-03, FAC-01). | Decided (2026-12-27) |
