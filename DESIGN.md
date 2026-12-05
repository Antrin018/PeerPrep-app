---
name: PeerPrep
description: A retro print-shop study app where every peer session is stamped, filed, and uniquely yours.
colors:
  electric-blue: "#1FA9FF"
  signal-violet: "#8A5BFF"
  print-purple: "#D27BFF"
  sky-accent: "#5AC8FF"
  ink: "#F5F5F7"
  muted-slate: "#6B6B78"
  void-black: "#000000"
  carbon-card: "#0D0D13"
  hairline: "#26262F"
typography:
  display:
    fontFamily: "Fraunces, Georgia, serif"
    fontSize: "clamp(2rem, 8vw, 3.5rem)"
    fontWeight: 600
    lineHeight: 1.05
    letterSpacing: "-1px"
  readout:
    fontFamily: "VT323, monospace"
    fontSize: "30px"
    fontWeight: 400
    lineHeight: 1
    letterSpacing: "normal"
  body:
    fontFamily: "Archivo, sans-serif"
    fontSize: "15px"
    fontWeight: 400
    lineHeight: 1.4
    letterSpacing: "normal"
  data:
    fontFamily: "IBM Plex Mono, monospace"
    fontSize: "13px"
    fontWeight: 500
    lineHeight: 1.3
    letterSpacing: "normal"
  label:
    fontFamily: "IBM Plex Mono, monospace"
    fontSize: "11px"
    fontWeight: 600
    lineHeight: 1.2
    letterSpacing: "1.8px"
rounded:
  sharp: "0px"
  input: "14px"
  card: "16px"
  chip: "20px"
  pill: "9999px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "14px"
  lg: "20px"
  xl: "24px"
components:
  button-cta:
    backgroundColor: "{colors.signal-violet}"
    textColor: "{colors.void-black}"
    rounded: "{rounded.pill}"
    typography: "{typography.body}"
    padding: "0 24px"
    height: "52px"
  button-retro:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.void-black}"
    rounded: "{rounded.sharp}"
    typography: "{typography.data}"
    padding: "0 24px"
    height: "52px"
  card-minimal:
    backgroundColor: "{colors.carbon-card}"
    textColor: "{colors.ink}"
    rounded: "{rounded.card}"
    padding: "20px"
  panel-retro:
    backgroundColor: "{colors.void-black}"
    textColor: "{colors.ink}"
    rounded: "{rounded.sharp}"
    padding: "0"
  input-field:
    backgroundColor: "{colors.carbon-card}"
    textColor: "{colors.ink}"
    rounded: "{rounded.input}"
    padding: "14px"
  chip-filter:
    backgroundColor: "{colors.carbon-card}"
    textColor: "{colors.ink}"
    rounded: "{rounded.chip}"
    padding: "6px 12px"
---

# Design System: PeerPrep

## 1. Overview

**Creative North Star: "The Printed Fingerprint"**

PeerPrep is a mobile study app dressed as a small print shop. Every peer session is treated like a physical record — stamped with a print number, filed on a mono ledger, framed by a hard 1.5px machine border, and marked with a fingerprint that is uniquely the learner's. The two ideas are inseparable and both point at the same future: a private, on-device study buddy trained on your own record. The *print record* is the archive; the *fingerprint* is the identity inside it. The interface should always feel like it is documenting real learning, not gamifying it.

The mood is playful, retro, and human without ever tipping into cute. It borrows from CRT terminals (VT323 readouts, scanlines), dot-matrix printers (dotted rules, dot-grid textures), and letterpress ID cards (inverted title strips, hard offset shadows). Big editorial Fraunces headlines carry voice; IBM Plex Mono carries every number, time, price, and ID like a ledger; Archivo does the quiet UI work. The app is **dark-first** — true black surfaces are the primary theme, with a light companion derived from the same roles. Color is rationed: electric blue is identity, violet is the single action, and warmth lives in type and texture, never in a body-background tint.

This system explicitly rejects three things named in the product brief. It is **not generic edtech SaaS** — no blue-gradient rounded-card dashboards, stock illustrations, cartoon mascots, or feature-soup home screens. It is **not a sterile corporate tool** — no gray data tables or default framework chrome. And it is **not childish or cutesy** — the retro-playful voice stays adult and crafted, speaking to a serious exam-prep audience as capable people.

**Key Characteristics:**
- Print-shop metaphor: stamp numbers, ID cards, ledger type, fingerprint marks.
- Dark-first true-black surfaces; a light companion built from identical roles.
- Four voices of type — editorial serif, CRT readout, mono ledger, quiet sans.
- Hard-edged retro chrome (1.5px frames, offset block shadows) beside a few soft minimal cards.
- Color rationed to identity (blue) + one action (violet); no decorative color.

## 2. Colors

A rationed, monochrome-leaning, blue-dominant palette: near-black or near-white surfaces carry almost everything, blues carry identity and indicators, and violet appears rarely as the single action. There is no orange and no green. Every color below is the dark (primary) value; the light companion uses the same role with a shifted value noted inline.

### Primary
- **Electric Blue** (#1FA9FF; light #0085F0): Identity. Prices in credits, key numbers, selected-nav indicators, focused input borders, the ID-card offset shadow. If a number matters, it tends to be blue.

### Secondary
- **Signal Violet** (#8A5BFF; light #8A6BFF): The one action per screen — the filled CTA, live/urgent pulse moments, alert banners. Maps to `colorScheme.tertiary`/`highlight` in code.

### Tertiary
- **Print Purple** (#D27BFF; light #8B2BE0): Subject tints and scarcity labels ("3 seats left"). Never a fill or a button — an ink accent only.
- **Sky Accent** (#5AC8FF, both modes): The small indicator pop — low-seat counts, the "Today" day marker, the newest roadmap node, ID-card print numbers. A brighter blue than the primary; never a fill. (There is no orange in the app; the theme's `indicator`/orange tokens are defined but unused.)

### Neutral
- **Ink** (#F5F5F7 on dark; #050507 on light): Primary text, and the "printed" fill for retro title strips and blocks.
- **Muted Slate** (#6B6B78, both modes): Secondary text, eyebrows, inactive icons, hairline labels.
- **Void Black** (#000000; light bg #F5F5F7): The app surface. True black on dark.
- **Carbon Card** (#0D0D13; light #FFFFFF): Card and input fills, one step off the surface.
- **Hairline** (#26262F; light #E3E3EA): Borders and 1px dividers.

### Named Rules
**The One Action Rule.** Signal Violet marks exactly one primary action per screen. If two things on a screen are violet, one of them is wrong. Its rarity is what makes the CTA read as *the* CTA.

**The No-Green Rule.** There is no green anywhere, by design — not for success, not for "go", not for subjects. Subjects tint blue/violet/purple; confirmation is carried by copy and layout, never a green.

**The Rationed-Color Rule.** The body background is never tinted for "warmth". Warmth comes from type, texture, and the print metaphor. Color on a surface is either identity (blue) or action (violet); everything else is ink, slate, and hairline.

## 3. Typography

**Display Font:** Fraunces (with Georgia, serif fallback)
**Body Font:** Archivo (with system sans fallback)
**Ledger/Mono Font:** IBM Plex Mono
**Readout Font:** VT323 (CRT indicator figures only)

**Character:** Four deliberately distinct voices, paired on strong contrast axes so they never blur together: an editorial serif for headlines and hero numbers, a warm geometric sans for UI, a mono ledger for all data, and a pixel-CRT face for the occasional big indicator. The mono is the soul — every time, price, count, and ID "speaks mono" like a printed record.

### Hierarchy
- **Display / Editorial** (Fraunces, w600, ~36–56px, line-height 1.05, letter-spacing -1): Screen titles, hero numbers, hero-sheet titles. A trailing "." or "," in a title is coloured (the Nothing-OS signature).
- **Readout** (VT323, ~30px): Big CRT indicator figures — stat rows, dashboard readouts. A deliberately different voice from the mono body.
- **Body** (Archivo, w400–w600, 14–16px, line-height ~1.4): Row titles, descriptions, general UI text. Cap prose at 65–75ch equivalent.
- **Data** (IBM Plex Mono, w500–w700, 12–16px): Every time, price, count, and ID. The ledger face of the print record.
- **Label** (IBM Plex Mono, w600–w700, 9–11px, letter-spacing 1.8, UPPERCASE): Eyebrows, section titles, field labels, card header strips.
- **Motto** (Fraunces italic, ~14px, muted slate): The quiet brand voice — "Learning has a fingerprint."

### Named Rules
**The Mono-Ledger Rule.** Any number a user could read off as a fact — a time, a price in credits, a count, an ID — is set in IBM Plex Mono. Numbers never sit in Archivo or Fraunces body runs. The ledger look is load-bearing.

**The Coloured-Dot Rule.** When a screen title ends in "." or "," the final mark is set in Signal Violet. It is the house signature; don't apply it to arbitrary punctuation mid-title.

## 4. Elevation

This system is **flat by default with hard, graphic shadows** — the opposite of soft Material elevation. Surfaces sit flat against true black; depth is a *print* effect, not an ambient one. The signature is the **hard offset block shadow**: a solid colored rectangle shoved 3–5px down-right behind a panel or button, like mis-registered ink. There is almost no soft blur, no diffuse ambient glow — the two exceptions are the raised nav block (a real Material elevation) and the frosted-glass nav bar on dark.

### Shadow Vocabulary
- **Print Offset** (`box-shadow: 4px 4px 0 <accent>`, no blur): Retro buttons and panels. The colored block is usually Electric Blue or an accent; it reads as a second ink pass, not a shadow.
- **ID-Card Offset** (`5px 5px 0 #0085F0`): The shared RetroIdCard's blue block — always this, always dark card.
- **Nav Block Lift** (Material elevation 6): The one genuinely raised element — the selected nav block popping out of the dock.
- **Nav Frost** (backdrop blur 18px, dark only): The floating dock blurs whatever scrolls beneath it, clipped to the notched silhouette.

### Named Rules
**The Hard-Ink Rule.** Offset shadows are solid color at zero blur. A soft, blurred, gray drop-shadow anywhere in the retro chrome is a bug — if it looks like a 2014 Material card, the blur is wrong. Softness is reserved for the nav frost and the nav block only.

## 5. Components

### Buttons
- **Shape:** Two families. CTA/outlined buttons are **pill-shaped** (StadiumBorder); retro buttons are **sharp** (0px, 1.5px ink border).
- **Primary CTA:** Filled Signal Violet, dark text, pill, min-height 52px, Archivo w700. Exactly one per screen (The One Action Rule).
- **Retro button:** Ink fill, surface-colored text, sharp 1.5px frame, optional colored Print Offset shadow, mono w700 uppercase label. The terminal/print voice.
- **Secondary / Ghost:** Outlined pill, hairline border, ink text, min-height 48px.
- **Text button:** Electric Blue label, no chrome.

### Chips
- **Style:** Carbon-card fill, hairline border, 20px radius, Archivo 13px label.
- **State:** Selected = Electric Blue at 18% alpha fill with a blue checkmark; unselected = card fill. Filter chips, not action buttons.

### Cards / Containers
- **Minimal Card (Style 1):** 16px radius, hairline **0.5px** border, carbon-card fill, 20px padding. Soft, quiet, tappable (wraps in a press-scale). Use for content that is *not* a print artifact.
- **Retro Panel (Style 3+):** Sharp 0px, **1.5px ink frame**, inverted mono title strip (ink bg, surface text), optional dot-matrix texture, optional CRT scanlines, optional Print Offset shadow. The machine/ledger container.
- **Outlined Section:** Sharp 1px full border with 1px hairline dividers between dense rows (transactions, settings, attendees).
- **Nesting is prohibited.** A card inside a card is always wrong here.

### Inputs / Fields
- **Style:** Carbon-card fill, 14px radius, hairline border.
- **Focus:** Border shifts to Electric Blue at 1.5px width. No glow.
- **Placeholder:** Muted slate — watch contrast on light mode.

### Navigation — Signature Component
The **floating notched dock** (`NavShell`). A monochrome rounded bar hovering above the content; the selected tab pops out as a raised high-contrast rounded-rect block nesting in a curved notch cut from the bar, with its label sitting in the bar beneath. On selection, block + notch *travel* together to the new tab (easeInOutCubic, 300ms) while icons/labels crossfade. On dark it's black frosted glass (18px backdrop blur, clipped to the notch); on light it's an opaque card with a soft shadow. Bar hides on scroll-down, returns on scroll-up. This is the app's most distinctive chrome — keep it monochrome and keep the travel.

### Retro ID Card — Signature Component
The shared `RetroIdCard`: always dark (black card, white text) in *both* app themes, dot-matrix texture, blue Print Offset shadow, tappable QR ("TAP TO SCAN"), a print number in the header. Used for the student ID and tutor studio. This is the clearest expression of the North Star — a filed, stamped, scannable record of a person.

### Ledger Row — Signature Component
`ClassRow`: mono clock anchored left, a thin subject-tinted vertical ridge bar as separator, content in the middle, credit price stacked value-over-"CR" on the right. Time is the structure, not decoration.

## 6. Do's and Don'ts

### Do:
- **Do** set every time, price, count, and ID in IBM Plex Mono (The Mono-Ledger Rule). Prices show the number then a small "CR" label.
- **Do** ration Signal Violet to one primary action per screen; use Electric Blue for identity/numbers.
- **Do** use hard, zero-blur offset shadows in solid color for retro chrome (`4px 4px 0`, `5px 5px 0`).
- **Do** keep the notched dock monochrome and let the block + notch travel together on tab change.
- **Do** carry warmth through type, texture (dot-matrix, scanlines, dotted rules), and the print metaphor — not through color.
- **Do** color the trailing "." or "," of a screen title in violet, and only that.

### Don't:
- **Don't** build **generic edtech SaaS**: no blue-gradient rounded-card dashboards, stock illustrations, cartoon mascots, or feature-soup home screens.
- **Don't** let it read as a **sterile corporate tool**: no gray data tables, no default framework chrome, no personality-free LMS layouts.
- **Don't** go **childish or cutesy**: no playschool colors or mascots — the retro voice stays adult and crafted for a Class-12 exam-prep audience.
- **Don't** use green anywhere — not for success, "go", or subjects (The No-Green Rule).
- **Don't** tint the body background for "warmth"; the surface is true black (dark) or true off-white (light).
- **Don't** nest cards, and don't put a soft blurred gray drop-shadow on retro chrome (The Hard-Ink Rule).
- **Don't** use more than one primary violet action on a screen.
