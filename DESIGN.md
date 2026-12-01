# Karinderiya POS — Design Direction (`DESIGN.md`)

## Identity & Personality
- **Product:** Karinderiya POS — a mobile-first point-of-sale and store management app for a Filipino karinderya (*Aling Nena's*).
- **Target Viewport:** Mobile-first (`390px` standard width, responsive up to tablet/web preview without horizontal overflow).
- **Tone & Copy:** Warm, practical, bilingual **Taglish / English** tailored to Filipino eatery staff and owners (e.g., *Magandang umaga*, *Magdagdag*, *Menu Setup*, *Active Utang*). No generic SaaS buzzwords or AI filler copy.

## Color System
### Light Mode (Default)
- **Background:** Warm Peach-to-Cream (`#FAF5EE` / `#FFF6E5`)
- **Card / Surface:** Crisp White / Paper Card (`#FFFFFF` / `#FFFDF8`)
- **Borders & Dividers:** Warm Sand (`#EDE4DA` / `#E8D7B9`), `1.0px`
- **Primary Accent:** Karinderiya Orange (`#C23500` / `#C93500`), pressed `#9E2800`
- **Active Soft Tint:** Soft Peach (`#FFF0E8`)
- **Primary Text:** Deep Espresso (`#1E1A17` / `#3A2417`)
- **Secondary / Muted Text:** Warm Taupe (`#75685E` / `#6A4F3F`)
- **Status Colors:**
  - Available / Success / Balanced: Leaf Green (`#1F7A3F`)
  - Warning / Low Stock / Rice Ring: Mustard (`#F2B705`)
  - Sold Out / Void / Error: Chili Red (`#B3261E`)

### Kitchen Mode (High-Contrast Dark)
- **Background:** `#121212`
- **Card / Surface:** `#1E1E1E` / `#1E1E20`
- **Borders:** `#2E2E32` (`2.0px–2.5px` for high-visibility legibility)
- **Text:** `#F5F5F5` primary, `#A8A29E` muted

## Typography
- **Font Family:** `Plus Jakarta Sans` (via `google_fonts`) across all Owner, Staff, and Auth screens.
- **Hierarchy:**
  - Page Titles: `20–22px`, `FontWeight.w800`, tight tracking (`-0.3` to `-0.4`)
  - Card Titles / Dish Names: `15–16px`, `FontWeight.w700`
  - Body / Labels: `13–14px`, `FontWeight.w500`–`w600`
  - Captions / Badges: `10–12.5px`, `FontWeight.w600`–`w800`

## Components & Layout Rules
- **Cards:** `BorderRadius.circular(24)` (or `20` for compact cards), `1px` `#EDE4DA` border, subtle drop shadow (`alpha: 0.04`, `blurRadius: 10`, `offset: (0, 3)`).
- **Floating Bottom Navigation:** Centered pill container (`borderRadius: 32`, `height: 64`, max width `420px`) with soft shadow; never clips or overflows on `390px`.
- **Interactive Controls:** Minimum `44x44` / `48x48` tap target or padded hit area; all buttons and switches must map to real controller actions.
- **Empty / Error / Loading States:** Always handle empty lists, zero stock, and async errors gracefully with clear Taglish/English feedback.
