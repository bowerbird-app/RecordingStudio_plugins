# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed
- The plugins directory page nav is back-only: `flat_pack_page_nav` uses the block form with `nav.with_back` to the host home page. There is no close (`×`) control, including when `?return_to=` is in the URL.

### Upgrade notes
- Hosts that overrode `plugins/index` and still want matching chrome should call `flat_pack_page_nav(round: true, style: :default) { |nav| nav.with_back(href: main_app.root_path, tooltip: plugin_copy("nav.home")) }`. The keyword `anchor_href` form also draws a close control.

## [0.14.5] - 2026-12-18

### Changed
- Custom plugin pictures render on a transparent square avatar. Transparent PNGs no longer sit on the muted grey tile. The puzzle-piece placeholder keeps the muted background.

### Upgrade notes
- Nothing to migrate. Hosts that render `plugin_icon` / `plugin_image` get the transparent picture wrapper. Do not pass a `bg-*` class on FlatPack Avatar; class merge drops it. The helper uses `style: "background-color: transparent"` instead.

## [0.14.4] - 2026-12-18

Tagged on `main` as `v0.14.4` while `version.rb` on the default branch still read `0.14.3`. This gem ships the avatar change as `0.14.5`.

## [0.14.3] - 2026-12-17

### Changed
- Installable-plugins dashboard cards set `data-turbo-frame="_top"` so an internal directory link navigates the full page instead of filling the lazy widget frame with Turbo "Content missing". External Connect cards still open in a new tab.

### Upgrade notes
- Nothing to migrate. Hosts that overrode the widget card should pass `data: { turbo_frame: "_top" }` on the clickable `FlatPack::Card` so directory links leave the dashboard frame.

## [0.14.2] - 2026-12-17

### Added
- `viewer_action` on a registered plugin. When `true`, a non-user plugin with an action URL shows its action button to workspace members with `:view` as well as `:edit`. Default is `false`, so existing plugins still hide the button from viewers.

### Upgrade notes
- Pass `viewer_action: true` on `RecordingStudioPlugins.register` for personal or device-local actions (for example PWA "Install app"). Omit it, or leave it `false`, to keep the `:edit`-only button. Host config `overrides` cannot set this flag.

## [0.14.1] - 2026-12-02

### Changed
- The plugins directory draws the plugin list inside one FlatPack Card with `border: :default`. The card sits in column 1 of the existing Grid (`cols: 2`, one `with_item(span: 1)`), under the directory page nav. Workspace plugins and inbound rows share that card. The empty-directory state and the inbound people modals stay outside the card. The rounded theme sets the card border width to 0. `border: :default` draws a 1px edge instead.

### Upgrade notes
- Nothing to migrate, and the registry, config, and host contract are unchanged. Hosts that render the gem directory view get the card under the page nav. A host that replaced `app/views/recording_studio_plugins/plugins/index` keeps its own markup. To match this release, wrap the column-1 lists in `FlatPack::Card` with `border: :default`.

## [0.14.0] - 2026-12-02

### Added
- The plugins directory sets `flat_pack_page_nav` with a history back control and a close link to the host home page. The close tooltip is `recording_studio.plugins.nav.home` ("Home").

### Changed
- The installable-plugins dashboard row keeps connected plugins. Each connected card shows the same FlatPack badge the directory uses for a connected plugin (`text` "Connected", `style: :success`, `size: :sm`). `CardItem` now includes `connected`.
- "Nothing to connect right now." shows only when `listings_for` returns no plugins. A row where every visible plugin is already connected stays content.
- The four-card cap and `truncated` count every visible plugin, connected or not.

### Upgrade notes
- Hosts that overrode `plugins/index` should call `flat_pack_page_nav(round: true, style: :default, anchor_href: main_app.root_path, anchor_tooltip: plugin_copy("nav.home"))` if they still want the back and close controls.
- Hosts that hid the dashboard row because everything was connected will now see those plugins, with a Connected badge on each connected card. Pass `connected` if you build a `CardItem` yourself.
- The empty message key is unchanged (`recording_studio.plugins.dashboard.empty`). It no longer means "nothing left to connect."

## [0.13.0] - 2026-12-01

### Changed
- Dashboard row and widget copy is an i18n key. `InstallablePlugins.empty_message`, `row_title`, and `show_more_label` return `recording_studio.plugins.dashboard.empty`, `recording_studio.plugins.dashboard.row_title`, and `recording_studio.plugins.dashboard.show_more`. Recording Studio Dashboard 0.8 looks the key up when it renders. Anything else raises `ArgumentError`.
- Dummy and development Gemfiles pin Recording Studio Dashboard `v0.8.0` (`~> 0.8`). The gemspec still does not depend on Dashboard.
- Dummy and development locks move Puma to `8.1.4` (`>= 8.1.2`), `websocket-driver` to `0.9.2`, and the dummy's Brakeman to `8.1.1`. Puma `8.1.1` and `websocket-driver` `0.8.2` fail bundler-audit. `.ruby-version` is `3.3.14`. Brakeman 8.1.1 flags Ruby through `3.3.13` for CVE-2026-132825.

### Upgrade notes
- Host apps must now pass these values as keys (a Symbol or a dotted lowercase String). Featured In passes the method results through, so it just works.
- Pin `recording_studio_dashboard` to `v0.8.0` with this release.

## [0.12.0] - 2026-11-19

### Changed
- Dummy and development Gemfiles pin Recording Studio `v7.8.0` (`~> 7.8`), Flatpack `v0.2.0` (`~> 0.2`), Oauth `v0.26.0`, Accessible `v0.58.0`, Admin `v2.20.0`, API `v1.21.2`, Attachable `v0.34.0`, Cache `v0.8.0`, Dashboard `v0.6.0`, Icons `v0.5.0`, Logs `v0.9.0`, Metrics `v0.10.0`, Moveable `v6.1.0`, Site Settings `v0.7.0`, Trashable `v1.3.0`, and Root Switchable `v0.17.0`. Dummy Google Drive stays `v0.7.0` and Dropbox stays `v0.6.0`. Gemspec floors are unchanged.
- Hosts MUST run the Recording Studio 7.4, 7.5 and 7.7 migrations if they have not.

### Upgrade notes
- flat_pack 0.2.0 is supported; hosts moving to 0.2 must remove the manual `flat_pack/heroicons` importmap pin and any `flat-pack--icon` controller registration.

## [0.11.0] - 2026-11-15

### Changed
- **BREAKING:** requires `recording_studio >= 7.0`, `< 8.0`, `recording_studio_oauth >= 0.22.0`, `< 1.0`, `recording_studio_attachable >= 0.28.0`, `< 1.0`, `recording_studio_accessible >= 0.44.0`, `< 1.0`, and `recording_studio_admin >= 2.16.0`.
- Dummy and development Gemfiles pin Recording Studio `v7.0.0`, Oauth `v0.22.0`, Attachable `v0.28.0`, Accessible `v0.44.0`, Admin `v2.16.0`, API `v0.24.0`, Logs `v0.8.0`, Root Switchable `v0.16.0`, Site Settings `v0.6.0`, Moveable `v5.0.0`, Trashable `v0.17.0`, Metrics `v0.9.0`, Cache `v0.6.3`, FlatPack `v0.1.376`, and Icons `v0.2.1`. Dashboard moves to `v0.5.0`. Dummy Google Drive moves to `v0.6.1` and Dropbox to `v0.5.1`. Those three tags are the releases that accept Recording Studio 7.
- Roots are created with `create_root_recording!(recordable, actor:)`. `root_recording_for` only finds an existing root.
- The dummy `authorize_write` callback allows every write. `allow_unauthorized_writes` stays on so a write can omit `Current.actor`.
- The dummy no longer defines `Recording.recording_studio_trashable_kept_sql`. Trashable 0.17 removed that method. Kept rows use `RecordingStudio::Recording.kept` and `RecordingStudio.kept_sql`.
- Admin 2.16 dropped `site_admin_recording_resolver`. The dummy sets `access_recording_resolver` only. Plugin staff pages read `context.access_recording`.
- Accessible `admin_root_resolver` must return that same admin root. The plugins section uses site blast radius, and Accessible 0.44 allows that radius only for the resolved admin root.
- Dummy locks pin Puma `>= 8.1.0` and msgpack `>= 1.8.7`.

### Upgrade notes
- Move hosts to Recording Studio 7.0 or newer, below 8.0, before installing this version. Install Oauth 0.22, Attachable 0.28, Accessible 0.44, and Admin 2.16 at the same time.
- Create roots with `RecordingStudio.create_root_recording!(recordable, actor:)`. `root_recording_for` returns the existing root or nil.
- Set `config.authorize_write`. Recording Studio 7 denies a write when that callback is missing and `allow_unauthorized_writes` is false. A nil actor still needs `allow_unauthorized_writes`.
- Drop `config.site_admin_recording_resolver`. Point Admin `access_recording_resolver` and Accessible `admin_root_resolver` at the staff admin root. The plugins section's site blast radius stays closed until Accessible resolves that root.
- Do not call `Recording.recording_studio_trashable_kept_sql`. Use `RecordingStudio::Recording.kept` or `RecordingStudio.kept_sql`.
- Install Recording Studio's `add_root_recording_id_to_recording_studio_events` migration when the host has not already. Events need `root_recording_id`.
- Raise Puma to 8.1.0 and msgpack to 1.8.7 or newer.
- Dashboard `v0.4.1`, Google Drive `v0.6.0`, and Dropbox `v0.5.0` do not accept Recording Studio 7. Use Dashboard `v0.5.0`, Google Drive `v0.6.1`, and Dropbox `v0.5.1`.

## [0.10.0] - 2026-11-14

### Changed
- **BREAKING:** requires `recording_studio >= 6.14.0`. Plugin appearance lookups and the default admin-root resolver read kept recordings through `RecordingStudio::Recording.kept` and `RecordingStudio.kept_sql`. The `recording_studio_trashable_kept_sql` call and the `respond_to?` guard around it are gone.
- Dummy and development Gemfiles pin Recording Studio `v6.14.0` and Trashable `v0.16.0` (`require: false`). This gem does not depend on Trashable. Trashable 0.16.0 registers the `trashed_at` filter on `Recording.kept`.

### Upgrade notes
- Move hosts that are still below Recording Studio 6.14.0 up to 6.14.0 or newer before installing this version. Install Recording Studio's `add_root_recording_id_to_recording_studio_events` migration. Events need `root_recording_id`.
- Install Trashable `v0.16.0` so `Recording.kept` hides trashed rows. This gem does not declare that dependency. Hosts that stay on an older Trashable still boot, and these lookups do not filter `trashed_at` until that filter is registered.
- The dummy defines `Recording.recording_studio_trashable_kept_sql` as `RecordingStudio.kept_sql` so the pinned Accessible, Admin, and API gems still boot. That method is not part of this gem.

## [0.9.0] - 2026-11-10

### Added
- Optional Recording Studio Dashboard widget `:installable_plugins`. It lists plugins the current person can still connect, using the same `listings_for` rules as the directory (workspace plugins for admins, inbound MCP clients for members by their own status). Cards show the display name and staff picture, or the puzzle-piece placeholder. Each card links to the directory, or to the existing inbound Connect URL. The row shows at most four cards and returns `truncated: true` when more remain, so a host row `action:` (Show more) can link to the directory. The widget registers only when `RecordingStudioDashboard` is loaded, and registration is idempotent.

### Changed
- Dummy and development Gemfiles pin Recording Studio Dashboard `v0.2.1`, Recording Studio `v6.3.0`, and Flatpack `v0.1.341` so the dummy dashboard can boot. Admin stays on `v2.5.1`. Runtime gemspec floors are unchanged.
- The plugins directory still uses FlatPack Grid `cols: 2`. All plugin rows sit in one `with_item(span: 1)`, so they occupy column 1 and column 2 stays empty.
- Inbound directory names use the same `plugin_directory_row` as workspace plugins. The name is a plain modal-trigger button (not a ghost FlatPack Button) so type size and left edge match Drive/Dropbox. That misalignment predates this PR: inbound names were a ghost Button in `List::Item` `leading:`.
- Dummy Calendar, Notes, and Linear workspace plugins expose a Connect POST (`/dummy_plugins/:key/connect`) so their directory rows are not actionless.

### Upgrade notes
- This gem still does not depend on `recording_studio_dashboard`. Hosts that want the widget add Dashboard themselves (`v0.2.1`), then place `:installable_plugins` on a dashboard:

```ruby
RecordingStudioDashboard.register(:home) do
  row :installable_plugins,
      title: RecordingStudioPlugins::Dashboard::InstallablePlugins.row_title,
      action: {
        label: RecordingStudioPlugins::Dashboard::InstallablePlugins.show_more_label,
        url: RecordingStudioPlugins::Dashboard::InstallablePlugins.directory_href
      } do
    widget :installable_plugins, span: 12
  end
end
```

- Dashboard 0.2.1 keeps a row `action:` only when `prepare` returns `Preparation.content(..., truncated: true)`. This gem does that when unconnected plugins exceed four. Empty and short lists hide Show more. Do not add a custom more-link inside the widget.

- Rebuild Tailwind so Dashboard and the new card row classes are included. Dummy links `RecordingStudioDashboard::Engine.root` under `vendor/engines/recording_studio_dashboard` and sources that path plus `lib/recording_studio_plugins/dashboard/**/*.rb`.
- Dummy and development locks now use Recording Studio `v6.3.0` and Flatpack `v0.1.341`. Hosts can keep older pins if they already satisfy Dashboard's `recording_studio ~> 6.2` and `flat_pack >= 0.1.331`. Do not raise this gem's gemspec floors for Dashboard.
- Copy lives under `recording_studio.plugins.dashboard.*`.
- Hosts that overrode `plugins/_inbound_listing` should match `plugin_directory_row` (icon + unpadded name button) so inbound names align with workspace plugin names.

## [0.8.1] - 2026-11-05

### Changed
- Lockfiles pin Rails 8.1.4.1, rack 3.2.8, nokogiri 1.19.7, loofah 2.25.3, and rails-html-sanitizer 1.7.2.

## [0.8.0] - 2026-10-28

### Changed
- Cloud Agent environment name is `recording-studio-plugins`. CI Postgres uses `recording_studio_plugins_test`.
- Directory actor and staff actor both resolve through `RecordingStudioPlugins::CurrentActor`.
- The plugins directory lays plugins out with FlatPack Grid (`cols: 2`) and List. The inbound name is a ghost Button that opens the people modal. Connect still uses `href:` on Button.

### Removed
- Tracked SimpleCov output under `coverage/` and `test/dummy/coverage/`. Those directories stay gitignored.
- Template leftovers: `docs/gem_template/`, dummy `test/dummy/.github/workflows/ci.yml`, unused `hello_controller.js`.
- Unused provider copy: `Listing#about`, `#setup_instructions`, `#usage_instructions`, `#documentation_url`, OauthAdapter and McpClientStatus `about`, KnownProviders `:about`, and `plugin_paragraphs`.

### Fixed
- Unreleased compare points at `v0.7.0...HEAD`. Changelog GitHub URLs use `RecordingStudio_plugins`.
- Gemspec description matches the README.

### Upgrade notes
- Do not call `Listing#about`, `#setup_instructions`, `#usage_instructions`, or `#documentation_url`. Those public methods were removed.
- Dummy and development Gemfiles pin FlatPack `v0.1.329`. Hosts that overrode `plugins/index` or `plugins/_inbound_listing` should match Grid plus List, and a ghost Button for the inbound name. FlatPack has no Stack component in this pin, so the connected-count line under the name stays a short paragraph.

## [0.7.0] - 2026-10-27

### Added
- Staff-only Admin section for plugin display names and one picture per registered plugin. The page lives on the admin root (`section :plugins`). Site staff can open it only while the current root is that Admin root, Admin's `access_recording` is that same recording, and they have the Accessible role there, plus the section's site blast radius. Workspace admins, members, and staff still in a workspace root get the existing forbidden page.
- `recording_studio_plugin_appearances` plus `recording_studio_plugins:migrations`. Each plugin key has a current appearance recording under the admin root. `plugin_key` is unique. `revise` writes a new appearance row and clears `plugin_key` on the previous snapshot. Attachable holds the optional picture (`max_file_count: 1`). Clearing the display name, or saving the registered name, stores no custom name and falls back to the registered name. Removing the picture falls back to no picture. The plugin key never changes.
- Directory and inbound modal use the display name. A custom picture renders next to the name with alt text equal to that name. Those pages load appearance recordings and pictures in one map per request.
- Appearance recordings are created when a site admin opens a plugin's edit page (so Attachable has a parent for the picture), when they save a name, or when they upload a picture. They are not created when staff open the staff list, and a view-only GET still does not create them.

### Changed
- Oauth Connect and Disconnect skip Turbo so the browser can follow the provider redirect.
- **BREAKING:** depends on `recording_studio_admin >= 2.5.1` and `recording_studio_attachable >= 0.22.0`.
- **BREAKING:** `plugin_setup_link` is now `plugin_setup_button`. An inbound row with an https setup URL shows Connect, not a "How to connect" link.
- Directory rows without a custom picture show a puzzle-piece placeholder next to the name, sized with the Connect button. The name sits centered in the row.
- Directory omits "Not connected" and hides a connected count of zero.
- Inbound Connect (ChatGPT, Grok Bot) still needs an https setup URL. Oauth Connect on Drive and Dropbox still posts to Oauth.
- Dummy Drive and Dropbox use the real gems when credentials exist; test and blank credentials keep the fake clients. Connect auto-approves on the dummy authorize page and returns as Connected.
- Inbound ChatGPT and Grok Bot rows use the Connect button label Connected when the current person is connected. The standalone Connected text next to the button is gone.
- The inbound Who's connected modal uses the plugin name as the title for members. For admins the title is Who's connected to that plugin, with no extra heading inside. The people table columns are Email, Role, Connected since, and Last used. The Email column shows the person's email. The two time columns show time ago in words, with a FlatPack Tooltip for the exact time.

### Removed
- **BREAKING:** public route `GET /recording_studio_plugins/:key` (`plugin_path`), `PluginsController#show`, and its view. There is no plugin detail page.
- **BREAKING:** the directory no longer calls provider `about`, `setup_instructions`, `usage_instructions`, or `documentation_url`.
- **BREAKING:** locale key `directory.details` and the modal "More about this" link.
- Dummy WordPress and Website embed plugins, and the doubled Grokbot registration.
- **BREAKING:** locale keys `detail.people_html`, `detail.person`, and `detail.app`, and the people table App column. Use `detail.people_title_html` and `detail.email`.

### Upgrade notes
- **BREAKING:** this gem now hard-requires `recording_studio_admin >= 2.5.1` and `recording_studio_attachable >= 0.22.0`. Pin Admin `v2.5.1` and Attachable `v0.22.0` on this stack. Do not move Admin to `2.6`/`2.7` here (those tags add Logs).
- Run `bin/rails generate recording_studio_plugins:migrations` then `bin/rails db:migrate`.
- Add `RecordingStudioPlugins::PluginAppearance` to `recordable_types`. Enable `section :plugins` on the admin root. Mount Admin and Attachable. Set `config.admin_root_types` and `config.admin_root_name` (or `config.admin_recording_resolver`) to the host's staff admin root. This gem does not default those. Point Admin `access_recording_resolver` and `site_admin_recording_resolver` at that same recording. Grant Accessible access on that root to site staff only.
- Remove host routes, links, and overrides that used `plugin_path` or `plugins#show`. Rename `plugin_setup_link` to `plugin_setup_button`. Do not rely on the directory to call `about`, `setup_instructions`, `usage_instructions`, or `documentation_url`.
- Hosts that overrode directory or inbound modal markup should show the display name and the optional picture, a Connect button only for an https inbound `setup_url` (omit it when the URL is missing or not https), no "Not connected" copy, and no 0 connected count. Oauth Connect on root plugins should still render when the provider `authorize_url` is a path or non-https URL. Staff plugin edit is an Admin-root page: do not open it from a workspace root.
- Hosts that overrode apostrophe copy should use the `_html` locale keys: `directory.description_html`, `empty.none.description_html`, `detail.people_title_html`, `detail.people_empty_html`, `forbidden.title_html`, `admin.unconfigured.title_html`, `admin.unconfigured.description_html`.
- Dummy (and hosts copying its switcher) must list the Admin root in `available_roots` after workspaces. Admin 2.5.1 `/admin` is 403 unless the current root is that Admin root.

## [0.6.0] - 2026-10-27

### Added
- Inbound MCP client plugins in the directory: ChatGPT and Grok Bot (`kind: :user`). Hosts register them with `RecordingStudioPlugins.register_mcp_client`. Status comes from Oauth `inbound_connection_status` / `inbound_connections`. There is no Connect or Disconnect on those rows. A "How to connect" link renders when `setup_url` is an https URL.
- Workspace admins see workspace plugins and inbound plugins. On the directory, the connected-people count sits under the plugin name. Clicking an inbound plugin opens a modal; the people list (name, role, app, connected since, last used) loads in that modal when it opens, and still on the detail page. Other members see inbound plugins with their own connected or not connected status. They do not see counts, connected-people names, the modal people section, or workspace plugins.
- `McpClientStatus` maps Oauth inbound answers onto the existing `Status` type. `setup_url` on registration is checked with `SafeUrl` (https only). `config.actor_label` names people on the list (default: name, then email, then "User"), loaded in one query per actor type when the modal or detail page asks.

### Changed
- **BREAKING:** `recording_studio >= 6.1.0` and `recording_studio_oauth >= 0.19.0`. Oauth 0.19.0 is the first release with `inbound_connection_status` / `inbound_connections` / `plugin_key`.
- Dummy and root GitHub tags: Recording Studio `v4.7.0` → `v6.1.0`, Flatpack `v0.1.213` → `v0.1.320`, Accessible `v0.18.0` → `v0.22.0`, Oauth `v0.19.0`, Admin `v2.2.0` → `v2.7.0`, API `v0.16.0` → `v0.14.0`, Attachable `v0.21.1` → `v0.15.0`, Metrics `v0.6.1` → `v0.5.0`. Cache `v0.5.0`, Logs `v0.4.1`, Site Settings `v0.2.0`, Trashable `v0.11.3` stay. Root Switchable `v0.9.0` → `v0.8.0` (same pin Oauth 0.19 uses; 0.9.0's switch page calls Flatpack APIs this stack does not have). Sibling gemspecs that still require Recording Studio below 6 are widened in `test/support/widen_recording_studio_requirement.rb`. Dummy lists Attachable Library and Placement, and overrides the Root Switchable switch page.
- `RecordingStudioPlugins.configuration.layout` is `nil` by default. Engine and dummy controllers call `recording_studio_layout`. Page headings come from `content_for :title` and `:subtitle`. Back uses `flat_pack_page_nav`.

### Upgrade notes
- Point host and dummy Gemfiles at Recording Studio `v6.1.0`, Oauth `v0.19.0`, Flatpack `v0.1.320`, and Accessible `v0.22.0`. Pin Admin `v2.7.0`, API `v0.14.0`, Attachable `v0.15.0`, and Metrics `v0.5.0` so the Oauth 0.19.0 stack resolves. API `v0.14.0` needs Metrics `< 0.6`.
- Replace `UsesDefaultLayout` / a hard-coded default layout with `recording_studio_layout { RecordingStudioPlugins.configuration.layout }`. Set `config.layout` to `nil`, a layout name, `false`, or `->(controller:) { ... }` (dummy uses the application layout for Devise).
- Set `content_for :title` (and `:subtitle` when you have one). Do not also render `FlatPack::PageTitle` for that same heading. Replace `recording_studio_page_nav` back arguments with `flat_pack_page_nav`.
- Run Oauth's migrations so registered apps have `plugin_key`. This gem still has no tables of its own.
- Register ChatGPT and Grok Bot in the host initializer. Staff set `plugin_key` on the Oauth app; this gem does not.
- There are no tables to migrate in this gem.

## [0.5.0] - 2026-10-26

### Removed
- **BREAKING:** `RecordingStudioPlugins::Catalog`, the directory search, the category filters and the `q`/`category` params, the details button, and the related locale keys. Hosts that override `plugins/index` or `_listing` markup need to update.
- The directory no longer shows plugin descriptions or the Attention message.

### Changed
- The plugins directory is a two-column list of items. Each row shows the plugin name on the left (no icon), and status plus action on the right. Connect and Connected are both secondary buttons. Connected still disconnects. Attention and Reconnect are unchanged. The name still opens the detail page, where Disconnect remains.

### Upgrade notes
- If you overrode `plugins/index` or `plugins/_listing`, match the list-item layout. Search and category filters are not on the directory anymore.
- `RecordingStudioPlugins::Catalog` is removed. Call `listings_for` if you were filtering through it.
- There are no tables to migrate.

## [0.4.0] - 2026-10-26

### Added
- Oauth root plugins in the directory. Hosts set `enabled_plugins` (default empty). The directory lists the intersection of that list and Oauth outbound providers with `kind: :root`.
- Built-in display names, descriptions, storage category, and icons for Google Drive and Dropbox. Host `overrides` still apply. Oauth is not asked for names or icons.
- Workspace admins see root plugins (`kind: :root`). Other workspace members do not, and the detail page 404s.
- Workspace connection status from `combined_connection_status`: connected, needs reconnect, or Connect. Connect and Disconnect are POST forms to Oauth (Disconnect uses `_method=delete`) with `owner=root`, `root_recording_id`, `return_to`, and a CSRF token.

### Changed
- **BREAKING:** `recording_studio_oauth >= 0.17.0` is a hard dependency. Hosts installing Plugins now also pull Oauth's stack (Admin, API, Cache, Metrics, Site Settings, Trashable) plus the pin bumps below.
- Dummy and root GitHub tags: Flatpack `v0.1.196` → `v0.1.213`, Trashable `v0.11.0` → `v0.11.3`, Metrics `v0.2.0` → `v0.6.1`. Oauth `v0.17.0` is pinned. Extra GitHub pins required to resolve Oauth: Admin `v2.2.0`, API `v0.16.0`, Attachable `v0.21.1`, Logs `v0.4.1`, Site Settings `v0.2.0`, and Cache `v0.5.0` on the root Gemfile. Attachable and Logs stay because they are GitHub-only transitives of Site Settings and API; Bundler cannot find them on RubyGems.

### Upgrade notes
- **BREAKING:** installing this gem now requires Oauth. Point host and dummy Gemfiles at Oauth `v0.17.0`, Flatpack `v0.1.213`, Trashable `v0.11.3`, and Metrics `v0.6.1`. Add the GitHub-only Oauth runtime gems Bundler cannot find on RubyGems (Admin, API, Cache, Metrics, Site Settings, Trashable).
- Set `config.enabled_plugins` for the Oauth providers this host should list. Register those providers with Oauth from the provider gem.
- Run Oauth's install and migrations on the host. This gem still has no tables of its own.
- Dummy registers `RecordingStudioApi::AdminApi` so CI eager-load can bootstrap Accessible grants. Hosts that already run Oauth's install already have this.
- There are no tables to migrate in this gem.

## [0.3.0] - 2026-10-22

### Added
- Plugin registry, directory, and detail page. Gems and hosts register plugins in Ruby. People browse them, read how to connect and use each one, and see a status the owning gem reports.
- Accessible `:view` gates the pages. Action links render for `:edit`.

### Upgrade notes
- This is the first plugins release. Add the gem, mount `RecordingStudioPlugins::Engine`, and register plugins.
- There are no tables to migrate.
- The directory does not connect, authorize, or store integration credentials. Owning gems report status through a provider.

## [Unreleased]

### Changed
- Dummy and root GitHub tags: Recording Studio `v4.2.1` → `v4.2.2`.

### Upgrade notes
- Point host and dummy Gemfiles at Recording Studio `v4.2.2`.

## [0.2.3] - 2026-10-01

### Changed
- Dummy and root GitHub tags: Recording Studio `v4.2.0` → `v4.2.1`, Accessible `v0.9.1` → `v0.10.1`, Root Switchable `v0.5.0` → `v0.5.1`, FlatPack `v0.1.177` → `v0.1.196`.
- Root and dummy lockfiles refreshed to current releases, including Rails `8.1.4`. The gem test suite requires `minitest-mock` because Minitest 6 moved `Object#stub` out of minitest.
- Dummy `image_processing` constraint `~> 1.2` → `~> 2.2`. `ruby-vips` is a direct dependency with `require: false`, because image_processing 2 treats the processor as optional and the app should boot before libvips is installed.
- Dummy schema includes the Accessible 0.10 `recording_studio_access_invitations` table.

### Fixed
- Dummy Tailwind now scans the installed FlatPack components and Recording Studio views. `tailwindcss:build` links those engines under `test/dummy/vendor/engines`, because git gems are checked out as `bundler/gems/<name>-<rev>` and the old `vendor/bundle/**/flatpack/` glob never matched.
- Dummy layouts load `flat_pack/application` (component CSS such as `.fp-button`) on both the Devise layout and the Recording Studio default layout.
- Dummy importmap pins `flat_pack/tiptap` and `flat_pack/local_time`, matching the FlatPack install contract.

### Upgrade notes
- Point host and dummy Gemfiles at Recording Studio `v4.2.1`, Accessible `v0.10.1`, Root Switchable `v0.5.1`, and FlatPack `v0.1.196`.
- Run `bin/rails generate recording_studio_accessible:migrations`, then `bin/rails db:migrate`, to add access invitations.
- Rebuild Tailwind after the FlatPack tag bump: `bin/rails tailwindcss:build`.
- Hosts still on `gem "image_processing", "~> 1.2"` should move to `~> 2.2` and add `gem "ruby-vips"` (or `gem "mini_magick"`).

## [0.2.2] - 2026-09-11

### Changed
- Gemspec `recording_studio` floor `~> 4.1` → `~> 4.2` so copied addons match Accessible 0.7+.
- Dummy Accessible tag `v0.6.0` → `v0.9.1`; FlatPack tag `v0.1.133` → `v0.1.177`. Recording Studio stays `v4.2.0`; Root Switchable stays `v0.5.0`.
- Root `Gemfile.lock` Rails `8.1.1` → `8.1.3.1` (with `json` `2.21.2`, `mail` `2.9.1`, `nokogiri` `1.19.4`) to match the dummy host lock and Active Storage CVE-2026-66066.
- Extra Cloud Agent skills now come from the plugin catalog (`skill-sources.json`) instead of a hardcoded extra URL. A missing or invalid catalog is skipped so Recording Studio skills still fetch. Failures still warn and exit 0.
- Docs and pin tests no longer mention `recording_studio/v3.0.0`, FlatPack `v0.1.133`, or Accessible `v0.6.0`.

### Added
- After skills, the Cloud Agent fetch hook lists plugin `*.mdc` rules from `RecordingStudio_cursor_plugin` into `.cursor/rules/` (gitignored, not packaged). A missing rules directory warns and skips. Failures still exit 0.
- Cloud Agent skill-fetch hook so copied addons load Recording Studio skills at Build time. `.cursor/environment.json` names the environment `recording-studio-gem-template`. `install` is `.cursor/install.sh`, which runs `.cursor/fetch-skills.sh` after provisioning. `snapshot` is omitted on purpose so Builds run install instead of reusing a laptop Personal snapshot. The script lists `recording-studio-*` skill ids from the public GitHub contents API and writes each `SKILL.md` into `.cursor/skills/` (gitignored, not packaged). Failures warn and still exit 0.
- Dummy Accessible migration for `depends_on_recording_id` (Accessible 0.8+).

### Upgrade notes
- Bump addon gemspecs to `spec.add_dependency "recording_studio", "~> 4.2"`.
- Point host/dummy Gemfiles at Accessible `v0.9.1` and FlatPack `v0.1.177` (Recording Studio tag stays `v4.2.0`).
- Run `bin/rails generate recording_studio_accessible:migrations` then `bin/rails db:migrate`. Do not hand-edit Accessible tables.
- Rebuild Tailwind after the FlatPack tag bump: `bin/rails tailwindcss:build`.
- Align root gem-suite `Gemfile.lock` Rails to `8.1.3.1` if it is still on `8.1.1`.

## [0.2.1] - 2026-09-01

### Added
- Full Cloud Agent development environment. `.cursor/install.sh` now provisions the whole stack at Build time on Cursor's default image — Ruby (pinned by `.ruby-version`), PostgreSQL 16, gem dependencies for both the gem and the dummy host app, the seeded dummy database, and compiled Tailwind/FlatPack CSS — then runs the existing `.cursor/fetch-skills.sh`. `snapshot` stays omitted so Builds run `install` as before.
- `.cursor/start.sh` per-boot hook that starts PostgreSQL and waits for readiness.
- `.cursor/environment.json` now declares `start` plus `rails-server` and `tailwind-watch` terminals and exposes port 3000, so a fresh Cloud Agent boots straight into a running, signed-in-ready dummy app.

### Notes
- The install script is idempotent; running it against a warm machine reuses the existing Ruby, packages, and gems.
- No gem runtime code changed. `.cursor/` files are excluded from the packaged gem.

## [0.2.0] - 2026-08-21

New addons copied from this template are born on Recording Studio 4.x.

### Added
- Gemspec dependency `recording_studio`, `~> 4.1`
- Dummy host wiring for Accessible (`enable_capability(:accessible, on: Workspace)`) and an opt-in `RecordingStudio::Capabilities::Example.to` mixin. `.to` wraps core 4.2.0 `include_for` (not a fourth verb, and not a raw `enable_capability` / `set_capability_options` path). Installing the gem does not enable the mixin globally; only dummy Workspace opts in.
- `bin/rename_gem` leftover-identity rewrite/verification for README, homepage, and changelog URLs that still say `RecordingStudioPlugins` or point at `bowerbird-app/recording_studio_plugins`

### Changed
- Dummy GitHub tags: Recording Studio `v4.2.0`, Accessible `v0.6.0`, Root Switchable `v0.5.0`, FlatPack `v0.1.133`
- Dummy authenticated layout is Recording Studio's default layout plus FlatPack CSS/JS; Devise keeps its own sign-in layout
- Dummy app security pins: Rails `8.1.3.1`, `json` `2.21.2`, `mail` `2.9.1`, Brakeman `8.0.6`
- Require `RecordingStudio::Hooks` and `RecordingStudio::Services::BaseService` from core instead of shipping copies

### Removed
- Copied `lib/recording_studio_plugins/hooks.rb` and `lib/recording_studio_plugins/services/base_service.rb`
- Product-shipped `ExampleService`
- Custom `flat_pack_sidebar` authenticated shell

### Upgrade notes
- Point dummy or host Gemfiles at Recording Studio `v4.2.0` (not `recording_studio/v3.0.0`)
- Add `spec.add_dependency "recording_studio", "~> 4.1"` to addon gemspecs
- Include `RecordingStudio::UsesDefaultLayout` (or set `layout "recording_studio/default_layout"`) for authenticated screens
- Delete any copied Hooks or BaseService files and require the core classes
- Keep recordable declarations; they are required, not a v3-only concern
- If Accessible is bundled, call `RecordingStudio.enable_capability(:accessible, on: Workspace)` (or your root type)

## [0.1.2] - 2026-07-21

### Changed
- Bumped the dummy app FlatPack dependency from `v0.1.33` to `v0.1.129`

## [0.1.1] - 2026-04-28

### Changed
- Bumped the dummy app FlatPack dependency from `0.1.2` to `0.1.33` and pinned it by tag in `test/dummy/Gemfile`

## [0.1.0] - 2025-12-04

### Added
- Initial release
- Rails mountable engine structure
- PostgreSQL with UUID primary keys support
- TailwindCSS v4 integration
- GitHub Codespaces devcontainer configuration
- Docker Compose setup with PostgreSQL and Redis
- Install generator for host applications
- Comprehensive README and documentation
- Basic test suite with Minitest

[Unreleased]: https://github.com/bowerbird-app/RecordingStudio_plugins/compare/v0.14.5...HEAD
[0.14.5]: https://github.com/bowerbird-app/RecordingStudio_plugins/compare/v0.14.4...v0.14.5
[0.14.4]: https://github.com/bowerbird-app/RecordingStudio_plugins/compare/v0.14.3...v0.14.4
[0.14.3]: https://github.com/bowerbird-app/RecordingStudio_plugins/compare/v0.14.2...v0.14.3
[0.14.2]: https://github.com/bowerbird-app/RecordingStudio_plugins/compare/v0.14.1...v0.14.2
[0.14.1]: https://github.com/bowerbird-app/RecordingStudio_plugins/compare/v0.14.0...v0.14.1
[0.14.0]: https://github.com/bowerbird-app/RecordingStudio_plugins/compare/v0.13.0...v0.14.0
[0.13.0]: https://github.com/bowerbird-app/RecordingStudio_plugins/compare/v0.12.0...v0.13.0
[0.12.0]: https://github.com/bowerbird-app/RecordingStudio_plugins/compare/v0.11.0...v0.12.0
[0.11.0]: https://github.com/bowerbird-app/RecordingStudio_plugins/compare/v0.10.0...v0.11.0
[0.10.0]: https://github.com/bowerbird-app/RecordingStudio_plugins/compare/v0.9.0...v0.10.0
[0.9.0]: https://github.com/bowerbird-app/RecordingStudio_plugins/compare/v0.8.1...v0.9.0
[0.8.1]: https://github.com/bowerbird-app/RecordingStudio_plugins/compare/v0.8.0...v0.8.1
[0.8.0]: https://github.com/bowerbird-app/RecordingStudio_plugins/compare/v0.7.0...v0.8.0
[0.7.0]: https://github.com/bowerbird-app/RecordingStudio_plugins/releases/tag/v0.7.0
[0.6.0]: https://github.com/bowerbird-app/RecordingStudio_plugins/releases/tag/v0.6.0
[0.5.0]: https://github.com/bowerbird-app/RecordingStudio_plugins/releases/tag/v0.5.0
[0.4.0]: https://github.com/bowerbird-app/RecordingStudio_plugins/releases/tag/v0.4.0
[0.3.0]: https://github.com/bowerbird-app/RecordingStudio_plugins/releases/tag/v0.3.0
[0.2.3]: https://github.com/bowerbird-app/RecordingStudio_plugins/releases/tag/v0.2.3
[0.2.2]: https://github.com/bowerbird-app/RecordingStudio_plugins/releases/tag/v0.2.2
[0.2.1]: https://github.com/bowerbird-app/RecordingStudio_plugins/releases/tag/v0.2.1
[0.2.0]: https://github.com/bowerbird-app/RecordingStudio_plugins/releases/tag/v0.2.0
[0.1.2]: https://github.com/bowerbird-app/RecordingStudio_plugins/releases/tag/v0.1.2
[0.1.1]: https://github.com/bowerbird-app/RecordingStudio_plugins/releases/tag/v0.1.1
[0.1.0]: https://github.com/bowerbird-app/RecordingStudio_plugins/releases/tag/v0.1.0
