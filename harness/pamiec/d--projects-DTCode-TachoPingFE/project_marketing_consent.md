---
name: project-marketing-consent
description: Marketing consent / first-login modal architecture — how it works and where the pieces live
metadata: 
  node_type: memory
  type: project
  originSessionId: bd447a20-50f0-42af-9fd9-8f0ea08cc846
---

**Model (corrected 2026-06-08, per owner):** MARKETING and NOTIFICATIONS are separate concerns.
- **Marketing = `Users` level.** Marketing contact = `Users.Email` + `Users.Phone`. Consent = ONE shared flag `Users.MarketingConsent` (bit). There is NO per-channel (email/sms) marketing consent — "jedna wspólna zgoda". Settings „Zgody marketingowe" (PBI #395) just toggles this flag via `PUT /owner/marketing-consent { consent }`.
- **Notifications = `ContactData` table** (rows of `ContactDataTypeId`→`ContactDataTypesDictionary` Code EMAIL/SMS/WHATSAPP, + `Value`). These are tachograph-reminder channels. **Never use ContactData for marketing.** (Earlier note below about a `MarketingChannels` table was WRONG — no such table; it's `ContactData`.)
- The first-login modal does BOTH: step 1 saves marketing (Users only, no ContactData — `SaveMarketingProfileStep1Async`), step 2 saves notification channels (ContactData). Step 1 NOT touching ContactData is correct, not a bug.

Marketing consents are collected in a **mandatory first-login modal** (`MarketingConsentModal`) that opens over the owner dashboard, NOT during registration.

**Why:** Moved to improve registration conversion — users first get in, then set preferences.

**How to apply:** When touching registration or the owner dashboard flow, remember this modal is the single place for consent + contact data (firstName, lastName, phone).

## Key files

**Frontend:**
- Modal: `src/app/owner/components/marketing-consent-modal/`
- Dashboard opens it: `src/app/owner/components/dashboard/dashboard.ts` (in `ngOnInit` if `marketingConsentCompletedAt` is null)
- Nudge banner: `src/app/owner/components/dashboard/components/sms-banner-nudge/` (shown when phone/WhatsApp missing after consent)
- Service: `src/app/owner/services/owner.service.ts` → `POST /owner/marketing-consent`
- DTO: `src/app/owner/DTO/Requests/save-marketing-consent.request.ts`

**Backend:**
- Endpoint: `Controllers/OwnerController.cs` → `POST /owner/marketing-consent`
- Repository: `Repositories/OwnerRepository.cs` + `Interfaces/IOwnerRepository.cs`
- SQL: `Repositories/Sql/OwnerRepository/UpdateMarketingProfile.Sql`, `UpsertMarketingChannel.Sql`
- New DB fields on Users: `FirstName`, `LastName`, `Phone`, `MarketingConsentCompletedAt`
- New table: `MarketingChannels` (UserId FK, ChannelCode: SMS|EMAIL|WHATSAPP|PUSH, IsEnabled)
- Migration: `Scripts/Script00009 - addMarketingProfile.sql`

## Detection logic

- Modal shows: `currentUser.marketingConsentCompletedAt == null`
- Nudge banner shows: consent completed BUT (`phone` is null OR WHATSAPP channel not enabled)

## AcceptTerms flow (complete-signup)

`/complete-signup` handles **only terms acceptance** now — no marketing consent checkbox. Used for social-login users who haven't accepted terms yet.
