# GBV Architecture: Before vs After Split

## Scope and confidence

This document reconstructs the probable pre-split architecture from the frontend contract and git history in this repository.

- Confidence: medium-high for API boundaries and flows
- Confidence: low for internal backend implementation details
- Verified constraint: this repository history starts after the split (initial commit is already frontend-only)

## What existed before split (inferred)

A single project likely hosted both UI and API in one development workflow, with one backend serving all domain routes under `/api` on port `8000`.

### Backend domain modules (inferred from active endpoints)

- `auth`
  - login + OTP verification/resend
- `users`
  - registration, profiles, safe locations, FCM token updates
- `alerts`
  - manual alerts, delivery status, retry failed channels, contacts, safe check-ins, live sessions
- `voice`
  - recording upload/listing, keyword endpoints
- `sensors`
  - devices/readings submission and retrieval
- `incidents`
  - incident CRUD, timeline, journal
- `ai`
  - triage, audits, chatbot tips, owner inbox, permission grants

### Identity and security flow

- Mobile app authenticates with JWT access/refresh tokens
- Login uses OTP verification in addition to credentials
- Access token is sent as `Authorization: Bearer ...`
- Device FCM token is synchronized to backend profile endpoint after login/startup

### Messaging and notifications

- Backend emits push events with scoped payloads (for example `ai-owner-inbox`, `emergency-contact`)
- Frontend routes by scope to in-app views and emergency delivery screens

## Current state after split (verified)

This repository is frontend-only (Flutter), and backend is consumed as an external dependency.

### Frontend boundaries

- UI and navigation: `lib/screens/*`, `lib/main.dart`
- State: `lib/providers/*`
- Domain models: `lib/models/*`
- HTTP service layer: `lib/services/*`
- API route contract: `lib/utils/api_config.dart`

### Backend contract expectations

- Base URL defaults to local backend (`localhost` or Android emulator host `10.0.2.2`)
- Build-time override with `--dart-define=API_BASE_URL=...`
- Route format assumes `/api/...` endpoints

## Gaps created by split

- Backend implementation is no longer co-versioned in this repository
- API contract drift risk increased (frontend endpoint assumptions vs backend changes)
- Environment config duplication risk if multiple API config files diverge

## Guardrails recommended for split architecture

- Keep one canonical API config source in frontend
- Add lightweight API contract tests for critical flows:
  - auth login/OTP
  - alert creation
  - incident creation/triage
  - voice upload
  - push-token update
- Version backend API (or maintain a changelog) and pin frontend compatibility windows
- Keep a shared endpoint map document under version control

## Notes from this update

- Generic `ApiService` URL construction was normalized to avoid accidental `/api/api/...` paths
- Legacy config wrapper retained for compatibility to prevent accidental import breakage
