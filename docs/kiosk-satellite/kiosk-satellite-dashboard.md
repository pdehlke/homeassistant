# Kiosk Satellite dashboard

A wall-tablet dashboard built on 2026-11-27 to replicate the design in the Reddit post
["Kiosk Satellite Custom Dashboard"](https://www.reddit.com/r/homeassistant/comments/1y60zxp/kiosk_satellite_custom_dashboard/)
on r/homeassistant. It is live at `https://hass.ehlke.net/dashboard-kiosk/kiosk`, as the new
`dashboard-kiosk` Lovelace dashboard. No existing dashboard was changed.

The code is a single custom card and lives outside this repo, in the public repository
[pdehlke/kiosk-satellite](https://github.com/pdehlke/kiosk-satellite), checked out at
`/Users/pde/src/github.com/pdehlke/kiosk-satellite`. It was published on 2026-11-29 at pde's
request.

## What the original post specifies

The post has five screenshots (Home, a Living Room view, a Bedroom view, the alarms and timers
dialog, and the music page) and a short description. The author's stated goals were guest-friendly
simplicity, no screen elements that are not needed, and a music hub reachable from anywhere. Every
interaction is two steps: pick an area in the left sidebar, then act. The sidebar lists rooms taken
from Home Assistant areas. Home is the hub, with cards that expand into dialogs. Every room shares
one layout: core devices pinned along the top, whether or not they are physically in that room,
and the room's own devices below. The music card sits in the bottom-left corner of the sidebar.

The post does not name a theme, a card library or any HACS components, and the author did not
answer the comment asking for YAML. Read from the screenshots, the UI is custom-coded: Inter type,
Lucide line icons, dark navy glass cards, a cyan accent for active state, amber for music and
orange for heating. The page was read from a copy pde saved locally, because Reddit served automated
fetches a block page and then a CAPTCHA.

## What was built

| Original element | Here | Why it differs, if it does |
| --- | --- | --- |
| Sidebar of areas, Home, Scenes | Same, from `hass.areas`, ordered by the `rooms:` config | Scenes is pinned below the room list, above Music. The room list must show every entry; see "The sidebar fits every entry" below |
| Clock card with battery, alarm and timer | Same; battery from the browser Battery Status API, or `battery_entity:` | |
| Weather with today's low/high, next change, sun arc | Conditions, a five-day forecast row and the AQI, laid out after the Clock dashboard's weather widget, with the sun arc kept | pde asked for the Clock dashboard's weather on 2026-11-28; see below |
| Cameras card | Security card for `alarm_control_panel.alarmo` | The instance has no `camera.*` entities; the Cameras card appears automatically if any are added |
| "N lights on / Turn all off" | Same, counting area-assigned lights that are not light groups | |
| Front door lock, "Tap to unlock" | Live power: solar, house and grid | The house has no real lock; see "The lock slot became a power card" below |
| Apartment heating with one target and Off/Auto/High/Low | North and South Lennox zones with a switcher; heat and cool targets in `heat_cool`; modes from `hvac_modes` | Both zones run `heat_cool` with a low and a high setpoint, so one target cannot represent them |
| "Shown on Home" favourites | Same, from `favorites:` | |
| Room core row: All lights, Fan, Air Purifier | All lights, Audio (the room's Crestron zone switch, showing its source), TV | This house has Crestron audio zones and TVs per room and no purifiers; Fan is used when a room has a fan and no audio zone |
| Room sensor and radiator target | Room temperature and humidity from area sensors, falling back to the room's thermostat; thermostat target | Only the Office and Dining Room have thermostats, so other rooms show these cards dimmed |
| Lights & plugs grid | Same; group lights show a member-count badge; dimmable lights get a slider | Every light here is on/off only, so no sliders appear today |
| Music page | Same layout; Music Assistant players, stations and playlists | No "This tablet" player, because the tablet has no Music Assistant player |
| Alarms and timers dialog | Same: three of each, presets, custom alarm, minute stepper | |

Additions the original does not show: a dimmed night clock (the sun button), an idle screen saver,
a tablet-local settings dialog (rooms to hide, 12- or 24-hour clock, chime test, screen saver) and a "Live" marker in place of
the seek bar for radio streams, which report no duration.

## Decisions and rejected options

### One custom card, not native Lovelace cards

**Rejected: native sections built from HACS cards** (button-card, a popup card, layout-card) with
UIX styling. The design needs a fixed sidebar beside a scrolling main area, room views generated
from areas, modal dialogs and alarms that ring locally. That would take browser_mod or a popup
card for the dialogs, one hand-built view per room (giving up the generation from areas), and dozens of
interlocking card configs. [lovelace.md](../../.claude/skills/home-assistant/references/lovelace.md)
also records that custom cards do not scale with their grid cell, which would make the fixed
proportions of this design a fight on every card. card-mod, the usual styling route, is
deprecated on this instance.

**Rejected: a standalone page in an iframe, the way Homie works.** Homie needs a long-lived token
in its `config.js`, and the deploy procedure exists largely to keep that token spliced on the host
and out of git. A Lovelace card receives the `hass` object and the logged-in user's session, so
it holds no credentials at all.

**Rejected: extending the Homie fork.** Homie has its own, different design. Carrying a second
design inside the fork would tangle two products that pde reviews and deploys separately.

### Theme

The installed themes were compared against the screenshots. Noctis is the closest (navy with a
cyan accent) and is what the new theme is derived from, but its surfaces are a lighter blue-grey
and it cannot reproduce the card's glass, type or icons. Those come from the post's custom code.
Frosted Glass, visionos and the iOS dark variants are further away. Liquid Glass is
development-only for the Office user under this repo's styling policy and was not considered.

So the card carries its own palette, and a new **Kiosk Satellite** theme
(`/config/themes/kiosk-satellite/kiosk-satellite.yaml`) matches it. The theme is set on the
dashboard's single view, so more-info dialogs opened from a tile's ⋯ button render in the same
cyan-on-navy. It changes nobody's profile theme.

### Font

The card and theme use Goudy Bookletter 1911, the font Homie shows as "Bladerunner" and uses as
its default, at pde's request on 2026-11-28. Homie's reasons for picking it, a free Goudy stand-in
for the Blade Runner title cards, are in the fork's `docs/pdehlke-customizations.md`. It replaced
Inter, which matched the post's screenshots, so this is a deliberate departure from the original.

It comes from Google Fonts in a single 400 weight, so the card's bold headings and clock are
browser-synthesised bold, the same as in Homie. Its figures are old-style, so digits in the clock
and temperatures sit at varying heights. The fallback is Georgia, then the generic serif. Checked
in Playwright on Home, Office and Music at 1024x640: nothing truncates or overflows that did not
before.

### Scenes match Homie's Scenes chip

On 2026-11-28 pde asked for the same scenes as Homie's Scenes chip. They were copied from Homie's
live configuration, which since v5 lives in Home Assistant storage
(`.storage/homie_dashboard.config`), not in the fork's `config.js`. The two agreed when checked.
The earlier list had a fifth entry, `scene.dinner_lights`, which Homie does not have; it was
dropped.

Each entry carries Homie's bubble semantics, described in
[homie-scenes-chip.md](../homie-dashboard/homie-scenes-chip.md):

| Scene | Runs | Glows when | Tap while glowing |
| --- | --- | --- | --- |
| Dinner | `script.scene_dinner` | `light.dinner_lights` is on | Turns it off, stops `media_player.crestron`, turns `remote.harmony_hub` off |
| Visitors | `script.scene_visitors` | All 32 of its lights are on | Turns all 32 off, then the same music stop |
| All AirPlay | `script.all_rooms_airplay` | All six Crestron audio switches are on | Runs the script again (`activate_only`) |
| AV Off | `script.all_av_off` | Never | Runs the script |

The music stop mirrors Homie's `stopPopupMusic()`, which its off branch calls on the Music chip's
player. It is spelled out per scene in the card config (`off:`) rather than built into the card,
so the card holds no knowledge of this house's Harmony hub. Icons are Lucide stand-ins for Homie's
hand-drawn ones: flame for the candle, users, speaker and volume-x.

**Rejected: plain entity ids that only run the script.** That was the first build. It never glows,
and tapping a lit Dinner reruns it where Homie turns it off, so the two dashboards would disagree
about the same button.

### The sidebar fits every entry

The sidebar is the table of contents, so pde's requirement (2026-11-28) is that every entry is
reachable on a 1280x800 tablet. The first build failed it twice over. The ten rooms needed about
430 design pixels and the list had 364, so the last rooms sat under a fade with a hidden
scrollbar. And every repaint rewrote the sidebar's markup, which reset the list to the top, so a
scroll was undone by the next state update.

Now room rows shrink from 44 down to a 32-pixel floor to fit, the three tool buttons share one
row with the Live indicator instead of taking a row of their own (the host name moved to a
tooltip), and the list's scroll position is carried across repaints. Restoring it has to come
after `_fit()` sizes the stage: before that the list does not overflow and the browser clamps
the position to zero, which is how the first attempt at the fix failed. A list that still
overflows, for example with more rooms configured, gets a visible thin scrollbar and the fade;
one that fits gets neither.

Checked at 1280x800 with the live ten rooms: all twelve entries visible with no scrolling, rows
42 screen pixels tall.

Adding A/V, Irrigation and NAS on 2026-11-28 made fifteen entries, which first overflowed by
about 48 design pixels and hid the last two. The sidebar's paddings were tightened and a compact
step added, smaller icon boxes and rows down to 26 design pixels, applied only when the
shrinking rows still overflow. All fifteen now fit with no scrolling at 1280x800 (rows 35 screen
pixels), 1280x720 (32) and 1024x640 (28). Should the list ever overflow again, it also scrolls the
current page's entry into view.

The TV entry made sixteen. They still fit with no scrolling: rows 33 screen pixels at 1280x800
and 26 at 1024x640, checked the same day. Fifteen for a non-admin, who has no NAS entry. With all 14 areas forced in the browser only, the list overflowed, scrolled
to its last entry, and stayed there through a repaint.

**Rejected: only making the hidden scrollbar visible.** Entries would still start out of sight,
and the repaint reset would still undo the scroll.

### The weather card follows the Clock dashboard

On 2026-11-28 pde asked for the weather card to look like the weather half of `dashboard-clock`'s
wall-clock card, AQI included, because the original layout left most of the card empty. It now
has, top to bottom: condition icon, temperature and condition text in one row; five forecast
columns of weekday, icon, low and high; the AQI; and the sunrise and sunset arc from the original
design, which still fits underneath. Tapping anywhere opens the five-day dialog as before.

Details copied from the Clock widget on purpose: the forecast starts with today's weekday rather
than "Today", each column puts the low above the high, and the AQI uses the same EPA band colours
as the Clock's `colorRules` (green to 50, yellow to 100, orange to 150, red to 200, purple to 300,
maroon above). The sensor is the one the Clock uses, set as the card's new `aqi:` key. Values come
from the same `weather.openweathermap` daily forecast, so the two dashboards show the same numbers;
checked side by side on 2026-11-28.

**Rejected: embedding the wall-clock card itself.** It would bring that card's fonts, its capped
sizes (see [clock-weather-widget.md](../native-dashboards/clock-weather-widget.md)) and its own
OpenWeatherMap provider bug into a design it was not drawn for, and the kiosk card renders its
views from template strings, so it has no slot to host another card.

Shipping it found a cache bug. The card imported `./icons.js` with no version, so a browser that
already had the file kept it after a deploy and the new haze icon rendered as the fallback house.
The import now carries `?v=` equal to `VERSION`, and `tools/deploy.sh` refuses to run when they
differ.

### A/V, Irrigation and NAS pages follow Homie's chips

On 2026-11-28 pde asked for the content of Homie's A/V, Irrigation and NAS chips as sidebar
entries. Entity lists came from Homie's live configuration in `.storage/homie_dashboard.config`,
and each page keeps the behaviour its Homie doc records:

- **A/V** follows [homie-av-chip.md](../homie-dashboard/homie-av-chip.md). It shows the AADS link
  state; All AirPlay, All Off and Refresh; the same freshness line, ageing every 30 seconds; and six
  room cards with power, source, volume and mute. Nothing is optimistic: a card or button is busy
  for the life of its service call, and the scripts are called as `script.<name>` so the call
  returns only when the walk is done. Source options and the volume range are read from the
  entities. Power and source stay usable on an off room. The card repaints its whole view on any
  change, so repaints are held while a source picker has focus, as they already were while a
  slider is held.
- **Irrigation** shows the six zones in two columns. "Start <zone>?" is confirmed in the card's
  own dialog before a zone turns on, matching Homie's `confirmStart`, and turning a zone off does
  not ask. A zone that Rachio has disabled reads `unavailable` and shows red as Disabled, the
  convention from [rachio-zone-disabled-alert.md](../rachio/rachio-zone-disabled-alert.md).
- **NAS** follows [homie-nas-chip.md](../homie-dashboard/homie-nas-chip.md): a four-state hero,
  volume and drive-temperature tiles, the health-checks list for both drives, system tiles with
  DSM update and fan mode left inert, and Open DSM unless the state is Healthy. Like Homie it is
  admin-only, here by reading `hass.user.is_admin` directly, so the kiosk tablet's non-admin
  login never sees it.

- **TV** follows [homie-tv-chip-samsung.md](../homie-dashboard/homie-tv-chip-samsung.md), added
  the same day at pde's request. The left card is Homie's Harmony half: Watch TV, Watch a Movie
  and All Off, the running Activity in a badge (so Airplay shows there with no button, as in
  Homie), and the Integra receiver's Vol −, Mute and Vol +, sent through Harmony and disabled while
  no Activity runs. The right card is the Samsung half: the set's real state ("TV off or
  unreachable" when it has left the network), one power button that stays busy until the set
  reports the new state and gives up after 30 seconds, and the eight-key pad, disabled while the
  set is off and never waiting on the previous press. Homie's shortcut list is empty, so no
  shortcut row renders. The sidebar badge reads On when the set is on or any Harmony Activity
  runs, Homie's glow rule. One departure: Homie highlights an Activity button optimistically at
  tap time; here it lights from `current_activity` when Harmony reports it.

The sidebar entries carry badges: A/V shows how many rooms are on and Irrigation how many zones
are running. The NAS entry turns red on Attention or Critical, using Homie's fixed `#FF5252`, not
the theme.

**Rejected: an iframe of Homie's overlays.** Homie's overlays are not addressable pages, and the
kiosk card already holds the session and the design language.

Verified on 2026-11-28 with live data: all three pages rendered (six rooms on AirPlay, North
disabled, NAS Healthy with every check filled). The irrigation confirmation opened and Cancel closed
it without a call. Loaded as the non-admin Homie Dashboard user, the sidebar listed 14 entries with
no NAS. The TV page rendered with Harmony on Airplay and the set off, its pad disabled. No A/V control,
TV button, zone start or DSM link was pressed, because each acts on the house or opens
an external page.

### The lock slot became a power card

The original's front-door lock card was first filled with `lock.poorly_installed_door`, which
turned out to be a template lock, not a device: pde has no Home Assistant door locks. On
2026-11-28 he chose to delete it and put a live power card in the slot.

Before deletion, `search/related` and a search of `/config` found nothing using either the lock or
the `input_boolean` behind it except each other and this dashboard, so both were deleted with the
Home Assistant MCP server's helper-removal tool. The tool reported that it could not take a backup
first, so the definitions are recorded here in case they are ever wanted again:

- `input_boolean.poorly_installed_door_locked`, storage id `poorly_installed_door_locked`, name
  "Poorly Installed Door Locked".
- A UI template lock "Poorly Installed Door" (config entry `01KZ9Q5PM847SYP4D93NR15XV4`): state
  `{{ 'locked' if is_state('input_boolean.poorly_installed_door_locked', 'on') else 'unlocked' }}`,
  lock action `input_boolean.turn_on` and unlock action `input_boolean.turn_off` on that boolean.

The power card shows solar, house and grid in kW from the same three sensors as the Clock
dashboard's Power Flow chart, in its colours (amber, blue, purple). Grid reads "Exporting" or
"Importing" because `sensor.homie_grid_flow` is negative while exporting. A tap opens "Today so
far", the Clock's Today So Far figures: produced, used, exported, imported and net export, from the
template helpers that card uses because they hold their last good value through a Sense dropout.

The card's lock support stays for other installations: it renders only when `power` is unset, and
the slot is left empty instead of saying "No lock" when no lock exists.

**Rejected for the slot:** an EV and vacuum status line (only two new facts, both rarely changing),
the shopping list, and widening "N lights on" across the empty space.

### Screen saver, after Homie's

Added on 2026-11-28 at pde's request, modelled on Homie's screensaver engine: after a stretch with
no touch the screen goes black, and a tap wakes it. As in Homie it is on by default with a
five-minute delay and a black screen, the mode Homie defaults to. The tablet Settings dialog sets
the delay (Never, 2, 5, 10 or 30 minutes) and the style (black screen, or the existing dim clock
that the sun button shows). Both are saved per tablet in `localStorage`, like Homie's settings.

Two details differ from Homie on purpose:

- **The waking tap is swallowed.** Homie dismisses on the first `pointerdown` and lets the tap
  carry on. Here the dashboard is not rendered at all while the screen is dark (the dim mode
  already worked that way), so it comes back under the finger. The wake starts on the first
  `touchstart`, `pointerdown` or `mousedown` anywhere, the dashboard returns when the finger lifts
  (or after 800 ms if no lift arrives), and clicks in the next 600 ms are dropped so the tap cannot
  press the button that appears under it.
- **One mode, no rotation.** Homie can rotate through several views. The kiosk has no full-screen
  views to rotate through, so the choice is the black screen or the dim clock.

The countdown waits while an alarm or timer is ringing and while a slider or source picker is
held, and a ringing alarm still wakes the screen.

Verified in Playwright with a three-second delay set in the page only: the screen went black with
the dashboard torn down; a click at the weather card's position woke it without opening the
forecast dialog; the countdown re-armed and blanked again; and a mouse moving every second kept it
awake. The tablet's own behaviour, such as whether FireOS or the kiosk browser dims the backlight
on its own schedule, has not been looked at.

**The first version did not wake on the TSW-1060.** It woke only on a `click` on the overlay
button, to avoid the click-through above. On 2026-11-29 pde reported that the panel blanked but
no touch dismissed it, while Homie's screen saver had always worked there. Homie wakes on a
document-level `pointerdown`, so the panel's browser evidently delivers those; why it produced no
`click` on the kiosk overlay was not established, because nothing records which browser engine the
panel runs and its console cannot be read from here. Rather than depend on any one event, the
wake now listens for the touch, pointer and mouse families together, the approach above. Verified
in Playwright by dispatching a touch-only sequence and a pointer-only sequence with no `click`,
both of which woke it, a held touch that woke it on the 800 ms fallback, and a real mouse click
on the weather card that woke it without opening the forecast, while a click a second later did
open it. Whether it now wakes on the TSW-1060 itself is for pde to confirm on the panel.

**Rejected: waking on the overlay's click alone.** It is what failed on the TSW-1060.

**Rejected: turning the backlight off.** A web page cannot control the tablet's backlight. That
would need the kiosk browser's own screen-off setting or a companion app, which is outside this
card.

### Smaller choices

- **Lucide icons, embedded.** Home Assistant's built-in MDI icons are filled and the screenshots
  are line icons. The 79 icons used are generated into `dist/icons.js` from `lucide-static`
  0.460.0 (ISC license) by `tools/build-icons.py`, so the card loads nothing from a CDN except
  its font.
- **A fixed 1024x640 design canvas scaled with CSS `zoom`.** This keeps the screenshot proportions
  on any landscape tablet. Sliders are native range inputs, so no code does pointer arithmetic
  under zoom. Checked at 1024x640, 1280x800 and 1280x720.
- **Alarms and timers live in the browser's `localStorage`.** "Rings on this tablet" is the
  feature. Home Assistant `timer` or `input_datetime` helpers would ring nowhere without an
  automation and a speaker. The cost: they ring only while the page is open, the tablet must
  allow audio (starting a timer unlocks Web Audio), and clearing site data loses them.
- **Repaints are driven by the entities the last render read**, comparing state-object identity
  on each `hass` update, the same idea as the relevance filter in the Homie performance audit. A
  repaint is skipped while a slider is held.
- **The dim mode renders only the clock.** Chromium composited the cards' `backdrop-filter` layers
  above a 92% black overlay and left their text at full brightness. Not rendering the dashboard
  at all fixed that, and it costs the tablet nothing.
- **Lennox settings switches are excluded from the room grid by integration, not by device.** Their
  away-mode switches hang off a sibling device of the thermostat, so excluding by device let two
  of them into the Office as "plugs" on the first deploy.

## Configuration

The live card config is in the `dashboard-kiosk` storage dashboard. Its keys:

| Key | Live value |
| --- | --- |
| `rooms` | Living Room, Kitchen, Dining Room, Office, Primary Suite, Guest Suite, Entry, Courtyard, Outdoor Kitchen, Outside |
| `favorites` | Kitchen Island, Globe Lamp, Dining Table, Entry Door, North Sink, Dinner Only |
| `climates` | `climate.casasolar_north_zone_1` and `_south_zone_1` as North and South Zone |
| `power` | `sensor.homie_solar_generation`, `homie_whole_house_load`, `homie_grid_flow`; today from `sensor.produced_today`, `used_today`, `exported_today`, `imported_today` |
| `weather`, `aqi`, `alarm_panel` | `weather.openweathermap`, `sensor.geronimo_pima_county_usa_air_quality_index`, `alarm_control_panel.alarmo` |
| `scenes` | Homie's Scenes chip: Dinner, Visitors, All AirPlay, AV Off (see below) |
| `av`, `tv`, `irrigation`, `nas` | Copied from Homie's A/V, TV, Irrigation and NAS chips (see below) |
| `music` | Default player `media_player.crestron`; seven Music Assistant players; `pinned` unset |

The dashboard root has a `kiosk_mode` block that hides the header and sidebar for non-admin users.
An admin sees the full-screen version by appending `?kiosk` to the URL.

## Deploying changes

`tools/deploy.sh` in the code directory uploads `dist/` and `theme/` by SFTP under temp names,
renames them into place, checks the card's md5 against the local file, bumps the Lovelace resource's `?v=`
to the `VERSION` constant in the card and reloads themes. Bump `VERSION` before deploying, or
browsers keep the cached card. It needs the SSH add-on running.

## Verification, 2026-11-27

In Playwright against the live instance, logged in with `$HA_TOKEN`:

- Every view and dialog was screenshotted and compared with the five reference images: Home, three
  room views, Scenes, Music, alarms and timers, five-day forecast, unlock confirmation, browse,
  settings, the ringing alert and the dim clock.
- Real clicks: room navigation; the Office "Pool Bath" tile turned the light on and then off, with
  the tile, the room's All lights tile and a WebSocket read of `light.office_pool_bath` agreeing
  (it ended `off`); a Work day alarm and a 10-minute timer were added, shown on the Home clock card
  with the countdown running, and deleted; ⋯ opened Home Assistant's more-info dialog.
- Not exercised, on purpose: Turn all off, unlock, thermostat changes, scenes and music playback
  or transfer. Each acts on the house while nobody is watching. They use the same service-call path
  that the light toggle proved.
- Nobody has looked at it on a physical tablet.
- Scenes, 2026-11-28: the four rendered with the right names and icons, and all four dark matched
  live state (Dinner's group off, 1 of 32 Visitors lights on, 0 of 6 audio zones on). No scene was
  tapped, so neither the glow-on state nor the off branch has been seen live.

## Open items

- **Which tablet runs it.** The design targets a landscape tablet. Point it at
  `/dashboard-kiosk/kiosk` and log in as a non-admin user for the full-screen view.
- **Pinned music.** `music.pinned` takes Music Assistant URIs such as `library://radio/34`. It is
  unset, so the four tiles are the most recently played stations. Which stations to pin is pde's
  call.
- **SiriusXM artwork does not load.** Music Assistant reports it as `http://` URLs. The card tries
  `https://` and falls back to a radio icon when that fails.
- **Alarm audio on the tablet.** Whether the tablet's browser allows Web Audio without a gesture
  after a reload has not been tested; if it does not, an alarm shows its alert silently until
  someone has touched the screen once.
