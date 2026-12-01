# Rise visual language

The rulebook every Rise screen follows, in all five apps. It is short on purpose: when a
screen needs something this file does not cover, decide, build it once as a shared
component, and add the rule here in the same pull request.

Tokens live in `contracts/tokens/brand.json` (generated to `rise_design` and `@rise/ui`).
Every value below has a token. Never type a colour, size or radius by hand.

## 1. Character

Rise is ink on white with one yellow action. The brand files (Estacionário: posts, folder,
pattern) are bold Selawik headings, a yellow rounded-square mark and a thin line pattern
of concentric rounded squares. Screens borrow exactly that and nothing else:

- **White page, ink text.** Most of every screen is `surface.background` (white) and
  `surface.textPrimary` (ink `#212121`).
- **One yellow thing per screen.** The main action is the only yellow fill. The logo is
  the only other yellow on screen.
- **Lines, not boxes.** Group with whitespace, alignment and 1 px `surface.border`
  dividers. No drop shadows on content. A bordered container is allowed for a form field,
  a code box, a table, a dialog and a banner; nothing else gets a box.
- **The pattern is a brand moment, not wallpaper.** The concentric-square pattern appears
  only on the first sign-in screen of each app (ink panel, `brand.pattern` lines) and
  nowhere inside the product.

## 2. Colour

| Use | Token | Rule |
| --- | --- | --- |
| Page | `surface.background` `#FFFFFF` | Default for every screen. |
| Sunken area | `surface.sunken` `#F6F6F4` | Admin and portal side navigation, table headers, skeletons. |
| Text | `surface.textPrimary` `#212121` | Headings and body. |
| Secondary text | `surface.textSecondary` `#55554F` | Hints, metadata. 7.4:1 on white, so it can carry real information. |
| Disabled text | `neutral.400` | Never for anything the user has to read to continue. |
| Lines | `surface.border` | 1 px dividers and field borders. |
| Main action | `brand.primary` `#EFAC1D` fill with `brand.onPrimary` ink text (9:1) | Pressed / hover: `brand.primaryPressed`. |
| Focus | `brand.ink`, 2 px | Fields, code boxes and keyboard focus on the web. |
| Brand panel | `brand.ink` with `brand.pattern` lines | Sign-in only. |

**Yellow is a fill, never a line or a text colour on white** (yellow on white is 2:1 and
fails WCAG AA). No yellow borders, no yellow links, no yellow icons on white.

**Status colours** are the same in all five apps and always come with a word (and on
mobile an icon). Colour alone never carries meaning.

| Status family | Colour | Soft background (banners) | Example words |
| --- | --- | --- | --- |
| Success / active | `semantic.success` | `semantic.successSoft` | Ativo, Entregue, Pago |
| Warning / waiting | `semantic.warning` | `semantic.warningSoft` | Bloqueado temporariamente, Pendente |
| Danger / failed | `semantic.danger` | `semantic.dangerSoft` | Erro, Recusado, Falhou |
| Info / in progress | `semantic.info` | `semantic.infoSoft` | Convidado, Em curso |
| Neutral / ended | `surface.textSecondary` | `surface.sunken` | Desativado, Cancelado |

In tables a status is a 8 px dot plus the word in body text, never a filled chip.

## 3. Type

Selawik only (no system fallback in screenshots). Weights: 400 body, 600 labels and
titles, 700 for display numbers and screen titles on the counter and courier apps.

| Token | Size | Use |
| --- | --- | --- |
| `hero` | 40 | Courier screen titles, big counter numbers |
| `display` | 32 | Screen title (customer, merchant); code digits |
| `titleLarge` | 28 | Merchant screen titles on phone |
| `title` | 22 | Section titles, dialog titles, web page titles |
| `bodyLarge` | 20 | Courier and counter body text |
| `headline` | 18 | Emphasised lines, list titles |
| `body` | 16 | Default body (mobile and web forms) |
| `label` | 14 | Field labels, buttons on the web, admin table body |
| `caption` | 12 | Web only, metadata that is not needed to act. Never on mobile. |

Line height 1.35 for body, 1.15 for titles. Text on mobile is never below 14. Numbers
that people compare (money, times, counts) use tabular figures.

## 4. Space, size and radius

Spacing scale (`space`): 4, 8, 12, 16, 24, 32, 48. Screen padding: 24 on phones
(customer and courier alike, so the courier's button stays wide), 32 on the tablet, 32
around web content. Between a label and its field 8, between fields 24, before the main
action 32 or more.

Control heights (`control`):

| Audience | Height | Minimum target |
| --- | --- | --- |
| Admin console (`webCompact`) | 32 | 32 with 8 px gap; keyboard first |
| Portal and admin forms (`web`) | 40 | 40 |
| Customer phone (`phone`) | 56 | 48 |
| Merchant counter (`counter`) | 64 | 56 |
| Courier (`courier`) | 72 | 56, and one per screen |

Radius: `sm` 8 for web controls, table menus and dialogs; `md` 12 for mobile buttons,
fields and code boxes; `lg` 20 only for the logo mark and bottom sheets. No pills
(`full` is for dots and avatars only).

## 5. Components and their states

Every interactive component has: default, focused, pressed/hover, disabled, loading (if
it starts work) and error (if it takes input). Shared code: `rise_design` and
`rise_core_ui` (Flutter), `@rise/ui` (web).

- **Primary button.** Yellow fill, ink label, full width on mobile, bottom of the screen
  inside the safe area. Loading: a small ink spinner replaces nothing; it sits left of
  the label, which changes to the progress verb ("A enviar…"), and the button keeps its
  width and ignores taps. Disabled: `surface.sunken` fill, `neutral.400` label.
- **Secondary button.** White, 1 px ink border, ink label. One per screen at most.
- **Text button.** Ink label, underlined, no fill. For "Usar email", "Alterar",
  "Reenviar código".
- **Text field.** Label always above the field (never placeholder-only). 1 px border,
  2 px ink when focused, `semantic.danger` 2 px with the message under it on error
  (icon + text: what is wrong and how to fix it). Hint text under the field in secondary
  text.
- **Phone field.** Fixed `+258` segment, a 1 px divider, then the 9 digits grouped as
  `84 123 4567` while typing. Numeric keyboard. The app only checks that 9 digits were
  typed; the core decides whether the number is valid (BR-1) and the screen shows its
  `detail`.
- **Code boxes.** One box per digit (4 for customers, couriers and merchants; staff codes
  use the length the API returns). The digits live in one hidden field, so paste and SMS
  autofill fill all boxes. The next empty box has the ink focus border. The code submits
  itself when complete; the main button stays for retrying after a network error.
  Error: all boxes get the danger border and the message under them.
- **Countdown text.** "Reenviar código em 0:27" in secondary text, becoming the text
  button "Reenviar código" at zero. The same component counts down a lock.
- **Inline banner.** Full-width strip with a 4 px left rule in the status colour, soft
  background, icon, one sentence and an optional action. Used for errors that need an
  action, offline, and locks. No toasts for errors.
- **Full-screen state.** Left-aligned title, one or two sentences, one action at the
  bottom. No illustration, no icon in a tinted circle.
- **Status text.** Dot + word (web tables), icon + word (mobile).
- **Tables (web).** 40 px rows in the portal, 36 px in admin, header on `surface.sunken`,
  1 px row dividers, numbers right-aligned, row actions in a menu at the end of the row.
- **Dialogs (web).** 480 px wide, title, the consequence in one sentence, fields,
  actions right-aligned (secondary, then primary). A required reason field for anything
  audited.

## 6. Layout per audience

**Rise (customer phone).** One column, 24 px side padding. Title at the top left, content
under it, the main action pinned to the bottom within thumb reach. Calm: lots of white,
one sentence per idea.

**Rise Merchant (counter tablet, landscape, and phone).** On a tablet in landscape the
screen splits: a fixed ink panel on the left (brand on sign-in, later the order queue)
and the work area on the right, content in a column of at most 560 px. Type one step up
from the customer app (`titleLarge`/`display` titles, `bodyLarge` text), 64 px controls,
very few words: staff glance from a metre away. The screen stays awake while open
(added with the order screens). Time-critical alerts take the whole screen.

**Rise Courier (phone on a motorbike).** One action per step and nothing else on the
screen: `hero` title, `bodyLarge` text, 72 px controls, code boxes 72×88. Pure ink on
white for sunlight; no secondary text on the main path. Back and change actions are
large text buttons, never small icons.

**Merchant Portal (desktop first, works on tablet).** Left navigation 240 px on
`surface.sunken`, store switcher at the top of it, the signed-in user at the bottom.
Content on white, max 1120 px wide, page title (`title`) with the page's main action on
the right of the same line. Forms in one column of 480 px.

**Rise Admin (desktop console).** Same frame as the portal but denser: 224 px navigation
grouped Operações, Parceiros, Clientes, Finanças, Configuração, Relatórios (a group shows
only when the user may open one of its screens), 36 px table rows, `label` size table
text, keyboard focus visible everywhere. Colour only for status; the only yellow is the
page's main action. The signed-in user and role sit at the top right.

## 7. Copy (pt first, en second)

- Portuguese as spoken in Mozambique, polite third person, no slang, no exclamation
  marks. Short sentences.
- Say what happened and what happens next: "Enviámos um código por WhatsApp para
  +258 84 123 4567." Errors say what went wrong and how to fix it, and show the API's
  `detail` when there is one.
- Verbs on buttons: "Receber código", "Confirmar", "Convidar". Progress uses the
  gerund: "A enviar…", "A confirmar…".
- Never: "Bem-vindo de volta!", "Vamos começar", "Ups! Algo correu mal".
- Formats: phone `+258 84 123 4567`; money `1 250,00 MZN`; dates `1 dez 2026, 14:05`
  in Africa/Maputo; durations `4:59`.
- English mirrors the Portuguese meaning, not word for word.

## 8. Motion

Motion explains a change; it never decorates. 120 ms (`motion.fast`) for pressed and
focus changes, 200 ms (`motion.base`) for a screen or dialog appearing, ease-out. No
bouncing, no shimmer faster than 1.2 s on skeletons, no animated illustrations. Respect
"reduce motion" on every platform.

## 9. The five states

Every screen designs all five, with the shared components:

| State | Pattern | Copy example |
| --- | --- | --- |
| Loading | Skeleton blocks in the shape of the content (`surface.sunken`), never a spinner for lists. Actions show progress in their button. | — |
| Empty | Full-screen state or table body: what this is, why it is empty, the next action. | "Ainda não há pedidos. Os pedidos novos aparecem aqui." |
| Error | Message + "Tentar de novo". What the user typed stays. | "Não foi possível carregar a equipa. Verifique a ligação e tente de novo." |
| Offline | Warning banner at the top; queued actions show "Pendente". | "Sem internet. Mostramos os últimos dados guardados." |
| No permission | What is missing and who can grant it. | "Precisa da função Administrador da plataforma. Peça a um administrador." |

Two app-wide states sit beside them: **forced update** (the core says the app is too
old: one sentence and "Atualizar") and **session ended** (sign-in screen with a banner
saying why).
