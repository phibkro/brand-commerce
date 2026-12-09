# Ferrum / Thorax — Phoenix concept 02

Run `mix local.hex --force`, `mix local.rebar --force`, `mix deps.get`, then `mix phx.server`. Open http://localhost:4000. Run `mix test` for domain tests.

## Changes
- Collection index is reverse chronological; Foundation is available, Vector is an upcoming concept release. Each has a dated four-stage timeline and Overview / Products / Lookbook / Materials sections.
- The next release is seeded 14 days after the current session starts, and Foundation 14 days before. These are illustrative dates, not real scheduled launches.
- Product gallery has thumbnails, next/previous navigation, colour and size selection. Graphite images are brightness-adjusted concept placeholders; only the hoodie has multiple distinct garment photographs. Other products use material-detail placeholders.
- Collection headings use original hand-drawn vector lettering with a squared O, not a distributed font. Other text uses the system monospace stack.
- Persistent development dock shares the same controls as the demo administration page. Select a collection, set the phase, set release date, move the preview clock, reset configuration or clear session data. The panel survives in-app navigation; refresh resets the LiveView session.
- `config :ferrum, demo_controls: config_env() == :dev` gates both the UI and mutation handlers at compile time. `MIX_ENV=prod mix phx.server` hides the dock and demo admin. This is not a production-ready deployment; demo data, secret and payment stubs still need replacing.
- Automatic phase uses teaser (>21 days before), preview (before release), live (first 30 days after release), archive thereafter. Manual mode is global; individual collection phases are retained as overrides.

## Limitations
No persistent database, payments or email. Vector has no purchasable products yet. All merchandise and prices are concept data. The runtime and dependencies are unavailable in the editing environment; changes and new tests are not compiled or executed here.

## V3 changes

- Inline campaign-specific email forms replace the global footer signup. Available drops link to shopping; upcoming drops invite joining; teaser and archived drops offer notification signup. Each submission carries its collection ID.
- Orbitron is used for collection display headings through Google Fonts; the interface retains its monospace typography. No font files are bundled. If the external stylesheet is blocked, headings fall back to monospace. For production, evaluate privacy and offline requirements and arrange appropriate local font hosting.
- The campaign views are LiveView states, not separate URLs. Demo controls can exercise each phase.
- Runtime compilation and browser testing were not available in the build environment.

### V3.1 error handling patch

Explicit Phoenix 1.7 HTML/JSON error renderers, a local SVG favicon, debug request logging, and endpoint smoke tests. Unknown routes should return HTTP 404 rather than fail while rendering an absent ErrorView. Run `mix test` to validate locally. The build environment did not have Elixir, so these tests were not executed here.


## V3.2 refinements

- Home hero now always uses the portrait image while campaign copy can still reflect the latest collection.
- Collection index now shows lighter release summaries instead of a full milestone timeline on every card.
- Collection detail replaces the large timeline block with a compact status panel.
- Waitlist CTA copy is now phase-aware (for example, `JOIN THE WAIT`) and no longer uses the term `drop` explicitly.
- Waitlist form spacing has been corrected to avoid button/input overlap.

## V3.3
- Actual URL routes: `/`, `/collections`, `/collections/:id`, `/shop`, `/products/:id`, and development-only `/admin`. Native LiveView patch links retain the current session and support browser history. Collection tabs and product selections remain local UI state. Reload still resets demo state. Invalid collection/product IDs redirect to their index.
- Journal removed; teaser phase has no anticipated badge, countdown or public release date. Collection index omits the redundant state description.
- Page entrance fade and small vertical movement; bag slides in/out with fading backdrop, Escape closes it, reduced-motion preference disables animations.
- Added direct-route endpoint smoke tests. Elixir unavailable here; tests and browser behavior still need local validation.

## V3.4 entrance motion

Page elements rise 18px and fade into place over 540ms, with staggered delays up to 280ms. Hero imagery fades separately. CSS-only motion respects reduced-motion preferences and uses existing route-keyed page containers. Runtime/browser validation remains pending.


## V3.5 campaign imagery

Two new collection campaign assets, three hoodie images, three tee images and two pants images. Original home hero retained. Some gallery images are cropped from a generated lookbook sheet. Graphite studio photos are simulated; editorial photos show black garments. These are concept images, not photographs of manufactured products.


## V3.6

- Replaced VECTOR collection detail-page imagery with three fresh campaign images generated for the collection identity.
- Updated VECTOR collection header, overview image, and lookbook images.
- Changed shop grid thumbnails to fill their frames with `object-fit: cover`.


## V3.7

Click the main product photograph or INSPECT to open the native modal gallery. Both galleries share the same LiveView image index and colour. Close with Escape, backdrop or CLOSE; arrow keys navigate inside the modal. VECTOR header uses the bottom-right quadrant of the first campaign photograph.

## V3.8

Fix native dialog lifecycle: mount only while open, close explicitly before sending close event, preserve open attribute across LiveView patches, restore scroll and focus on removal. Chromium hook-level regression checks passed; full Phoenix runtime not tested.


## V3.9

- New high-resolution frontpage hero portrait; existing collection imagery unchanged.

## Render deployment

Create a Blueprint from this repository using `render.yaml`, or create an Elixir Web Service with build command `bash build.sh`, start command `_build/prod/rel/ferrum/bin/ferrum start`, and environment variables `MIX_ENV=prod` and `SECRET_KEY_BASE` (generate with `mix phx.gen.secret`). Render provides the external hostname and port. No database is needed. Demo controls are disabled in production. This is a simulated storefront, not a real checkout or persistent mailing list.

Run `mix deps.get` locally and commit the generated `mix.lock` before deploying for reproducibility. The release configuration has not been compiled in the packaging environment.
