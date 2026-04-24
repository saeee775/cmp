# High-Level Rewiring Plan

This document summarizes the high-level strategy for rewiring the Cirq app to align with the Supabase schema and fix the onboarding/persistence issues.

## 1. Authentication & Profile Synchronization (Foundation)
- Sync `public.profiles` with `auth.users` on every session start.
- Move from local-only "onboarded" flags to DB-verified profile completeness.
- Store the user's `college_id` globally for app-wide context.

## 2. Onboarding Flow Refactor
- Implement "Resume from last step" logic.
- Add Avatar upload and ID card storage handling.
- Correctly populate the `profiles` table with UUID-based foreign keys.

## 3. Product Listings & College Context
- Refactor `fetchProducts` to filter by `college_id` by default.
- Update `createProduct` to handle multi-image arrays (`image_urls text[]`).
- Link listings to the current user's profile UUID.

## 4. Messaging & Conversations
- Align `conversations` and `messages` tables with `profiles(id)`.
- Update chat models to correctly join profile data for names and avatars.

---
*Individual detailed plans will be created for each part before execution.*
