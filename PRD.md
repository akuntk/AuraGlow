# Product Requirements Document (PRD)
## Project Name: AuraGlow - AI Personal Color & Vibe Analyst
**Version:** 1.0.0 (MVP)
**Platform:** iOS (Native)
**Target Audience:** Gen Z & Millennials (US/EU Market) seeking style advice and "vibe checks."

## 1. Product Vision
AuraGlow is an AI-powered personal stylist that analyzes a user's selfie to determine their "Seasonal Color" (e.g., Summer, Winter) and "Aura Vibe." It combines technical color analysis with "mystical/aesthetic" emotional value to drive subscriptions.

## 2. User Flow (The Happy Path)
1.  **Onboarding:** User opens app -> 3-slide tutorial (Building anticipation) -> Camera Permission.
2.  **Input:** User aligns face in a "Smart Frame" -> App checks lighting -> User takes photo.
3.  **Analysis (The Magic):** Loading animation (3-5 seconds) showing "Scanning Skin Tone," "Analyzing Eye Color," "Calculating Aura."
4.  **Teaser (Freemium):** -   Result Screen A: Shows "Your Season is: Winter" (Free).
    -   Result Screen B: Shows 4 color palettes, but 3 are locked (blurred).
5.  **Paywall (Monetization):** User clicks to unlock full report -> Pop-up Paywall ($6.99/week with 3-day trial).
6.  **Full Report (Premium):** -   Unblurred color palettes.
    -   "Aura Description" (Personality/Vibe text).
    -   "Virtual Try-On" (Overlaying best colors on the user's photo).

## 3. Functional Requirements

### 3.1 Smart Camera & Input
-   **Interface:** Custom camera view (AVFoundation).
-   **Feature:** Real-time lighting detection.
    -   *Logic:* Calculate average pixel luminosity. If < threshold, show overlay "Move to brighter light."
-   **Guidance:** Oval overlay to center the face. Haptic feedback on capture.

### 3.2 Analysis Engine (Local + Simulated AI)
-   **Skin Tone Detection:** Extract average color from cheek/forehead area (ignoring eyes/lips).
-   **Algorithm:** Convert RGB to LAB color space.
    -   Determine Undertone: Cool (Pinker) vs. Warm (Yellower).
    -   Determine Contrast: High vs. Low.
-   **Output:** Map calculated values to one of the 4 Seasons (Spring, Summer, Autumn, Winter).

### 3.3 The "Glow" UI (Aesthetics)
-   **Theme:** Dark mode by default. Neon gradients, glassmorphism (blur effects).
-   **Animation:** Smooth transitions. The scanning process must look "high-tech" and "magical" (particle effects).

### 3.4 Monetization (RevenueCat)
-   **Products:** Weekly Subscription ($6.99) with 3-Day Trial.
-   **Gates:** -   Access to "Best Colors" list.
    -   Access to "Avoid Colors" list.
    -   Access to "Virtual Drape" (Changing background color behind user).

## 4. Copywriting Tone
-   **Style:** Gen Z, Mystic, Empowering, Direct.
-   **Keywords:** Glow, Aura, Vibe, Unlock, Radiate.
-   **Example:** Instead of "Analysis Complete," use "Aura Revealed."

## 5. Success Metrics (Analytics)
-   Photo Capture Rate.
-   Paywall View Rate.
-   Trial Start Rate (Target: >5%).