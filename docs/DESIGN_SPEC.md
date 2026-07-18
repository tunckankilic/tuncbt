# TuncBT Design System — v1 "Forest & Bronze"
> Handoff spec for Claude Code. Maps 1:1 to Flutter Material 3.
> Identity: calm productivity. Primary = forest green. Accent = bronze ("tunç" = bronze in Turkish) — reserved for the FAB, referral code, Admin badge, and sent-bubble tail. Font: Manrope (replaces Poppins). Shapes: soft — pill buttons, 20px cards, 28px sheets.

## 1. Color tokens — M3 ColorScheme

### Light
| Slot | Hex |
|---|---|
| primary | #266A48 |
| onPrimary | #FFFFFF |
| primaryContainer | #C2EFD3 |
| onPrimaryContainer | #062D1A |
| secondary | #4E6357 |
| onSecondary | #FFFFFF |
| secondaryContainer | #D3E8DA |
| onSecondaryContainer | #0B1F15 |
| tertiary | #96702A |
| onTertiary | #FFFFFF |
| tertiaryContainer | #F5E0B8 |
| onTertiaryContainer | #2F2306 |
| surface | #F6F8F4 |
| onSurface | #171D19 |
| surfaceContainerLowest | #FDFEFC |
| surfaceContainerLow | #EFF3ED |
| surfaceContainer | #EAEFE8 |
| surfaceContainerHigh | #E7ECE5 |
| surfaceContainerHighest | #DEE5DC |
| onSurfaceVariant | #404944 |
| error | #BA1A1A |
| onError | #FFFFFF |
| errorContainer | #FFDAD6 |
| onErrorContainer | #410002 |
| outline | #707973 |
| outlineVariant | #C0C9C1 |
| inverseSurface | #2C322E |
| inversePrimary | #8FD5AC |

### Dark
| Slot | Hex |
|---|---|
| primary | #8FD5AC |
| onPrimary | #003920 |
| primaryContainer | #075232 |
| onPrimaryContainer | #ABF2C7 |
| secondary | #B5CCBB |
| onSecondary | #21352A |
| secondaryContainer | #374B3F |
| onSecondaryContainer | #D1E8D6 |
| tertiary | #E8C57C |
| onTertiary | #402D00 |
| tertiaryContainer | #5C4519 |
| onTertiaryContainer | #FFE2AE |
| surface | #0F1411 |
| onSurface | #DFE4DD |
| surfaceContainerLowest | #0A0F0B |
| surfaceContainerLow | #171C18 |
| surfaceContainer | #1B211C |
| surfaceContainerHigh | #252B26 |
| surfaceContainerHighest | #303631 |
| onSurfaceVariant | #C0C9C1 |
| error | #FFB4AB |
| onError | #690005 |
| errorContainer | #93000A |
| onErrorContainer | #FFDAD6 |
| outline | #8A938C |
| outlineVariant | #404944 |
| inverseSurface | #DFE4DD |
| inversePrimary | #266A48 |

### Semantic extras (ThemeExtension)
| Token | Light | Dark |
|---|---|---|
| success | #157F6D | #6FD3B8 |
| warning | #B4690E | #EDB35A |
| sentBubble | #CDE9D6 | #2C4A38 |
| onSentBubble | #0F2A1B | #D5ECDC |
| sentBubbleTime | #5B6B5F | #9DBBA6 |
| receivedBubble | #EBF0E9 | #232A24 |
| onReceivedBubble | #171D19 | #DFE4DD |
| bubbleTail | = tertiary | = tertiary |

### Task category colors (7)
| Category | Light | Dark |
|---|---|---|
| Meeting | #4A7CB8 | #8FB4E0 |
| Development | #2E8F8A | #6FCBC5 |
| Design | #8A67C0 | #BBA0E6 |
| Operations | #C06B3E | #E8A177 |
| Finance | #A9821F | #D9B95C |
| Maintenance | #607891 | #9FB4C8 |
| Event | #B85F86 | #E39AB8 |

Chip fill = category color at 15% alpha blended over surface (`Color.alphaBlend(cat.withOpacity(.15), surface)`); dot + label = full category color. Avatar backgrounds reuse these colors; avatar initials always #FDFDFD.

## 2. Typography — Manrope (`GoogleFonts.manropeTextTheme()`)
Full TR (İıĞğŞş) + DE (ÄÖÜß) coverage. One family, weight-driven hierarchy.

| Style | Size / Weight / Tracking | Use |
|---|---|---|
| displaySmall | 36 / w800 / -0.5 | Rare, hero moments |
| headlineMedium | 28 / w800 / -0.25 | Auth screens ("Welcome back") |
| headlineSmall | 24 / w700 / 0 | Task detail title (22–24) |
| titleLarge | 20 / w700 / 0 | App bar titles |
| titleMedium | 16 / w700 / +0.1 | Card & list-tile titles |
| titleSmall | 14 / w700 / +0.1 | Section headers, member names |
| bodyLarge | 16 / w500 / +0.15 | Chat messages, descriptions (14.5–16) |
| bodyMedium | 14 / w500 / +0.2 | Supporting copy, comments |
| bodySmall | 12 / w500 / +0.3 | Timestamps, meta, helper text |
| labelLarge | 14 / w700 / +0.2 | Buttons |
| labelMedium | 12 / w700 / +0.4 | Chips, badges |
| labelSmall | 11 / w700 / +0.4 | Smallest badges |

Rules: never below 12px; weights 500 body / 700 emphasis / 800 brand; no w400 on tinted surfaces (AA). DE strings run ~35% longer — buttons size by padding not fixed width, titles ellipsize at 2 lines, chip rows wrap.

## 3. Shape · Spacing · Elevation · Motion

**Radii:** buttons & chips & search = pill (999) · text fields = 16 · cards, list tiles, FAB = 20 · chat bubble = 20 with 6 on the anchored corner (sent: bottom-right 6; received: bottom-left 6) · sheets, dialogs, drawer edge = 28. Comment bubbles: 4/16/16/16.

**Spacing (4px base):** 4 icon↔label · 8 chip gaps · 12 list gaps · 16 card padding · 20 screen margin · 24 section breaks · 32/40 auth & empty states. Hit targets ≥44px (icon buttons may render 34–38px inside a ≥44px hit area).

**Elevation — tint over shadow:**
- L0 flat (app bar, nav, chips): surface tiers only
- L1 resting cards: surfaceContainerLowest (light) / surfaceContainerLow (dark), no shadow, no border
- L2 raised on scroll: surfaceContainer + `0 1 2 rgba(0,0,0,.08)`
- L3 FAB/dialog/drawer/menu: `0 8 24 -6 rgba(10,30,20,.28)`
- Hierarchy comes from container tint, never gray borders.

**Motion tokens:**
- Press: scale 0.97, 120ms ease-out (every tappable)
- List entrance: fade + 12px rise, 240ms, stagger 30–40ms, `Easing.emphasizedDecelerate` = cubic-bezier(.05,.7,.1,1)
- Chat send: bubble scale 0.9→1 anchored at tail corner, 220ms
- Done toggle: check fill 200ms, tint cross-fade 250ms
- Screen transitions: fadeThrough 300ms
- Rules: nothing >350ms; enter ease-out, exit ease-in; animate transform/opacity only; honor `MediaQuery.disableAnimations` / prefers-reduced-motion.

## 4. Component specs

**FilledButton** — h48 (52 on auth), pill, px24, labelLarge; primary/onPrimary; pressed overlay onPrimary 10% + scale .97; disabled onSurface 10% bg / 38% fg.
**OutlinedButton** — h48, pill, 1.5px outline stroke, label in primary; hover/press: primary 6% wash.
**TextButton** — h44, pill, primary label.
**TextField (filled)** — h56, r16, fill surfaceContainerHigh, NO stroke at rest; floating label 10.5/600 onSurfaceVariant; focus: 1.5px primary stroke + 12% primary halo; error: error stroke + helper text in error.
**Task card** — r20, p16, fill surfaceContainerLowest (dark: Low). Row1: category chip (dot 7px + label, 15% tinted pill) + due chip right (normal: onSurfaceVariant; near-due: warning; overdue: errorContainer pill with `event_busy`). Row2: title titleMedium, 2-line max. Row3: assignee avatar 24 + name + comment count. **Done state:** 72% opacity, title onSurfaceVariant, success `check_circle` (filled) + "Done" chip.
**Member tile** — r20, min-h 68, avatar 44. Line1: name (nowrap, ellipsize); Line2: role badge + e-mail (ellipsize). Admin badge: tertiaryContainer pill + filled `shield_person`; Member: outlined pill. Quick actions (34–38px circles): in-app chat = primaryContainer/`forum`, WhatsApp = success 18% tint/`call`, e-mail = secondaryContainer/`mail`.
**Chat bubbles** — max-w 78%, p 10×14, bodyLarge. Sent: sentBubble, radius 20/20/6/20, bronze tail wedge (12px triangle, tertiary) at bottom-right, timestamp sentBubbleTime + read checks (`done`/`done_all`) in tertiary. Received: receivedBubble, radius 20/20/20/6, no tail. Date pill centered: surfaceContainerHigh, labelMedium.
**App bar** — h64, surface, flat; title titleLarge + team subtitle 11/600 onSurfaceVariant; raises to surfaceContainer on scroll.
**Navigation drawer** — modal, w 296–304, surfaceContainerLow, right edge r28, L3 shadow. Header: team tile (r16 primary square) + name + counts; referral-code card (tertiaryContainer, mono code, copy + share); user row + role badge. Items: h50 pill rows, active = secondaryContainer fill + filled icon; Chat shows count badge (primary pill). Footer: dark-theme toggle row + Sign out in error.
**FAB** — extended, h56, r20, **tertiary/onTertiary** (the bronze moment — never reuse for other buttons), icon `add` + "New task"; collapses to icon on scroll; L3 shadow.
**Chips** — h32–36, pill. Filter selected: primary fill/onPrimary ("All") or category 18% tint + category-colored label+border; unselected: outlined (outlineVariant border, onSurfaceVariant label).
**Dialog** — r28, surfaceContainerHigh, L3; title 18/700, body bodyMedium onSurfaceVariant; destructive action = filled error button.
**Snackbar** — inverseSurface, r12, body 13/500 onInverseSurface, action label in inversePrimary; enters with rise 200ms; auto-dismiss 2.6s.
**Empty state** — 64px r24 primaryContainer icon tile, title 16/700, body bodySmall, one FilledButton.

## 5. Navigation model
Drawer retained (redesigned as team hub, see above) + bronze FAB for "new task" on the task feed. Destinations: Tasks (default), Team, Chat, Invite members / Notifications / Team settings; footer: theme toggle, sign out. Screen transitions: fadeThrough.

## 6. Screen blueprints (360×690 baseline)
- **Login:** 72px r24 primary "T" tile → headlineMedium greeting → e-mail + password fields → FilledButton h52 "Sign in" → TextButton "Forgot password?" → divider "NEW TO TUNCBT?" → OutlinedButton "Join with referral code" (`key` icon) → TR/EN/DE language pills bottom-center.
- **Task feed:** app bar (menu, "Tasks", team subtitle, search, avatar 32) → horizontally scrolling filter chips ("All" + 7 categories) → task cards (gap 12, staggered entrance) → extended bronze FAB bottom-right.
- **Task detail:** app bar (back, "Task", edit, more) → category + due chips → headlineSmall title → segmented status pill (container surfaceContainerHigh r999 p4; selected segment primary fill; done state fills success) → meta card (surfaceContainerLow r20: assignee row w/ swap action, created-by row) → description → comments thread (avatar 30, name+time, bubble r 4/16/16/16 surfaceContainerLow) → comment input bar (pill field + 46px primary send circle).
- **Members:** app bar (menu, "Team", person_add) → pill search → "12 MEMBERS" label → member tiles → invite banner pinned bottom (tertiaryContainer r20: `key`, "Invite with referral code", mono code, bronze Share button).
- **Chat 1:1:** app bar (back, avatar 38, name, "Online" w/ success dot, mail, more) → date pill → bubbles → input bar (44px attach circle, pill field, 46px primary send). Send flow: sent bubble pops in → typing indicator (3 blinking dots in received bubble) → reply → checks turn `done_all` bronze.
- **Group chat:** same as 1:1 + sender name in labelSmall (category-colored) above received bubbles.

## 7. Flutter starter snippet
```dart
const seed = Color(0xFF266A48);
final lightScheme = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF266A48), onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFC2EFD3), onPrimaryContainer: Color(0xFF062D1A),
  secondary: Color(0xFF4E6357), onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: Color(0xFFD3E8DA), onSecondaryContainer: Color(0xFF0B1F15),
  tertiary: Color(0xFF96702A), onTertiary: Color(0xFFFFFFFF),
  tertiaryContainer: Color(0xFFF5E0B8), onTertiaryContainer: Color(0xFF2F2306),
  error: Color(0xFFBA1A1A), onError: Color(0xFFFFFFFF),
  errorContainer: Color(0xFFFFDAD6), onErrorContainer: Color(0xFF410002),
  surface: Color(0xFFF6F8F4), onSurface: Color(0xFF171D19),
  surfaceContainerLowest: Color(0xFFFDFEFC), surfaceContainerLow: Color(0xFFEFF3ED),
  surfaceContainer: Color(0xFFEAEFE8), surfaceContainerHigh: Color(0xFFE7ECE5),
  surfaceContainerHighest: Color(0xFFDEE5DC), onSurfaceVariant: Color(0xFF404944),
  outline: Color(0xFF707973), outlineVariant: Color(0xFFC0C9C1),
  inverseSurface: Color(0xFF2C322E), onInverseSurface: Color(0xFFF6F8F4),
  inversePrimary: Color(0xFF8FD5AC),
  shadow: Color(0xFF000000), scrim: Color(0xFF000000),
);
// Dark: same slots with the Dark table above.
// TextTheme: GoogleFonts.manropeTextTheme() + weight overrides from §2.
// Semantic extras + category colors: ThemeExtension<TuncColors>.
```

## 8. Do / Don't
- DO drive done/overdue/category states from tokens, not ad-hoc colors.
- DO keep bronze scarce: FAB, referral, Admin badge, bubble tail/checks only.
- DON'T use pure white/black surfaces; whites are green-tinted per tables.
- DON'T use borders for card hierarchy — container tints only.
- DON'T exceed 350ms animations or animate width/height (transform/opacity only).
- DON'T let DE labels truncate buttons — pad, wrap, or ellipsize at 2 lines.
