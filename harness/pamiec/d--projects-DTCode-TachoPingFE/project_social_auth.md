---
name: project-social-auth
description: Social login (Google/Facebook/Apple) is implemented but needs OAuth app registration + secrets before it works
metadata: 
  node_type: memory
  type: project
  originSessionId: 45f295c5-f3f8-4c97-919f-04887f9e7b32
---

Social login/registration (Google, Facebook, Apple) was added on 2026-05-29 as a backend-driven OAuth2 Authorization Code flow with full-page redirects (no popups). FE buttons (`loginWithProvider`) just redirect to `GET {api}/auth/external/{provider}/start`; BE `ExternalAuthController` does the code exchange, sets the same HttpOnly session cookies as normal login, then redirects to FE `/auth/callback`.

**Still required before it actually works (not in code):**
- Register the app in Google Cloud / Facebook for Developers / Apple Developer; redirect URI = `{CallbackBaseUrl}/auth/external/{provider}/callback` (points at the BACKEND, dev: `https://localhost:7233`).
- Fill the `ExternalAuth` section in `appsettings.json` / user-secrets: Google ClientId+ClientSecret, Facebook AppId+AppSecret, Apple ClientId(ServiceID)+TeamId+KeyId+PrivateKey(.p8). All blank by default.
- Apple uses `response_mode=form_post` (POST callback) and a client-secret JWT signed ES256 from the .p8 key.

**Design choices:** new accounts get Role TRIAL + IsActive=true (no OTP); verified email auto-links to an existing password account; links stored in `ExternalLogins` table; new social accounts have `TermsAcceptedAt = NULL` which makes FE route them to `/complete-signup` (consent screen calling `POST /auth/acceptTerms`) before `/owner`. `consentGuard` enforces this on `/owner`.

id_token signatures are NOT JWKS-verified — tokens come straight from the provider token endpoint over TLS (CSRF state + PKCE + nonce are still validated). See `OAuthHelpers.ReadIdToken` comment.
