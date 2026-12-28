# Firefox Add-ons (AMO) Listing — Mold Growth Risk Calculator

- **Name:** Mold Growth Risk Calculator
- **Gecko ID:** `mold-growth-risk@waterdamageseagoville.com`
- **Category:** Other / Productivity
- **Homepage URL (store field only):** https://waterdamageseagoville.com/
- **Support URL:** https://github.com/nbkdevs/mold-growth-risk
- **Privacy Policy:** `listings/PRIVACY_POLICY.md`

## Summary (no site mention)
Estimate indoor mold growth risk, dew point, and remaining EPA 24–48 hour drying window from elapsed wet hours, humidity, temperature, and wet materials.

## Description (no site mention)
Assess indoor mold growth urgency after a leak or flood directly from your Firefox toolbar.

Features:
- Quick-fill presets for Fresh Spill, Overnight Leak, and Delayed Flood scenarios
- Inputs for hours since water exposure, indoor temperature, relative humidity, primary wet material porosity, and active drying status
- Calculates a 0–100 Mold Risk Score, risk tier badge (Low / Moderate / High / Critical), Magnus-Tetens dew point, and remaining EPA 48-hour drying window
- Prioritized practical drying actions and one-click plain-text summary copy
- Runs 100% offline with zero permissions and no telemetry

Disclaimer: General informational guidance only. Makes no health claims or insurance coverage promises and is not a substitute for an on-site professional inspection.

## Permission Justifications
- `permissions: []` — Zero permissions requested. All calculations execute locally inside `popup.html` and `popup.js` with no host access, no tab access, and no background scripts.

## AMO Reviewer Notes
1. Click the toolbar icon to open the popup.
2. Click any preset or adjust Hours Since Wet, Relative Humidity, Temp, Material, and Active Drying.
3. Verify score, dew point, 48h window, and action steps update instantaneously offline with zero network calls.
