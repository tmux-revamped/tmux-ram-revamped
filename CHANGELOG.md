# Changelog

## [4.1.0](https://github.com/tmux-revamped/tmux-ram-revamped/compare/v4.0.1...v4.1.0) (2026-12-29)

### Bug Fixes

* **ci:** keep node_modules out of coverage gate ([66a5c95](https://github.com/tmux-revamped/tmux-ram-revamped/commit/66a5c956978e077611d2871091b9fc5a62fda7a5))
* offer no file after a fish option's value ([96502d1](https://github.com/tmux-revamped/tmux-ram-revamped/commit/96502d1642fcb387b1dbb4ed6af03a1b2b8cc781))

### Features

* draw shorter ram forms on narrow clients ([577d4bd](https://github.com/tmux-revamped/tmux-ram-revamped/commit/577d4bd289cf657f6c094101468f2c95f89f0a93))
* drop detail placeholders on narrow clients ([29af37a](https://github.com/tmux-revamped/tmux-ram-revamped/commit/29af37a54147091d136f0f6e82ef95bd3712beef))
* notify when memory is almost full ([87bc4e4](https://github.com/tmux-revamped/tmux-ram-revamped/commit/87bc4e4fc6f22cf934cae65f16a020f0a18ae526))

## [4.0.1](https://github.com/tmux-revamped/tmux-ram-revamped/compare/v4.0.0...v4.0.1) (2026-12-01)

### Bug Fixes

* meet the family's lint and test rules ([3cf576b](https://github.com/tmux-revamped/tmux-ram-revamped/commit/3cf576b004832b0d129e06e50ba92c106f84d971))

## [4.0.0](https://github.com/tmux-revamped/tmux-ram-revamped/compare/v3.0.0...v4.0.0) (2026-11-19)

* feat!: rewrite the plugin in POSIX sh ([0d99f44](https://github.com/tmux-revamped/tmux-ram-revamped/commit/0d99f446793ac3f881bc478ae443fbdc377c8902))

### BREAKING CHANGES

* the script moved from src/ram.sh to
bin/ram-revamped, and a placeholder is printed by
"ram-revamped status NAME", where it was "ram.sh NAME". bash is no
longer required. A tmux option set to nothing now means its default,
where it used to stay empty, so a label set to nothing keeps its Nerd
Font glyph. A figure with no source is empty, where the used and
available percents read 0. @ram_revamped_detail_interval now times
the pressure and the top process only.

## [3.0.0](https://github.com/tmux-revamped/tmux-ram-revamped/compare/v2.0.1...v3.0.0) (2026-11-18)

### Bug Fixes

* keep the meminfo popup open ([0fff16c](https://github.com/tmux-revamped/tmux-ram-revamped/commit/0fff16cb7110739afee03250c0363561a6d740e6))

### Documentation

* add the settings and value rules ([045ce93](https://github.com/tmux-revamped/tmux-ram-revamped/commit/045ce931079e8212d31bba6f3cf07c7566405fa2))

### Features

* add a shared desktop notifier ([609da7f](https://github.com/tmux-revamped/tmux-ram-revamped/commit/609da7fc1c94223d6cf0f78b1b90208e98e812dd))
* **family:** accept bot updates in the audit ([0bdbed5](https://github.com/tmux-revamped/tmux-ram-revamped/commit/0bdbed594793da3d5d14bd9464de124ea4f12118))

### BREAKING CHANGES

* decided on its own, apart from the alias rule, which
is about names.

## [2.0.1] - 2026-10-27

### Fixed

* A plugin directory whose path holds a space or an `&` broke every status-line
  placeholder and the popup key: `/bin/sh` split the path at the space and
  backgrounded the command at the `&`, and bash 5.2 replaced the `&` with the
  placeholder. The path is now shell-quoted.
* Switching from options mode back to jobs mode left the background process
  running. Jobs mode now releases it, and it exits on its next tick.

## [2.0.0] - 2026-10-17

### Added

* `#{ram_pressure_fg_color}` colors the pressure metric by the same low, medium,
  and high thresholds as RAM usage, so pressure follows the tier palette like the
  other values.

* `@ram_revamped_render 'options'` replaces the `#()` calls with tmux option
  reads, written by one background process per server every
  `@ram_revamped_interval` seconds, 5 by default. tmux reruns a `#()` call on every redraw, so a
  shared bar ran each one about once a second and painted values one by one.
* `@ram_revamped_fixed_width 'on'` pads each value to its widest form, and
  `@ram_revamped_<metric>_width` sets one metric's width, so a value changing
  length no longer shifts the rest of the status line.
* Metric labels. `@ram_revamped_<metric>_label` prints an icon or word before a
  value only when the value is not empty, and `@ram_revamped_icons` set to
  `nerd` labels every metric from a Nerd Font set. The default adds no labels.

### Changed

* **Breaking:** the detail popup moves from `prefix + M` to `prefix + M-r`, the
  key the family allocation gives this plugin, so `M` goes back to tmux's own
  clear-mark binding. Set `@ram_revamped_popup_key` to `M` to keep the old key.
* The options-mode background process reads every option it needs in one tmux
  call per tick, sends its cache writes and published values in a second, and
  keeps its functions out of the environment of the commands it runs. vm_stat
  fields are read in bash instead of a grep pipeline per field, which started
  about 36 processes per sample. Pressure, breakdown, absolute, commit,
  reclaimable and top process refresh every `@ram_revamped_detail_interval`
  seconds, 60 by default.

### Fixed

* `doctor` on Linux reported swap and pressure as fed by `vm_stat`, a macOS
  tool, so it always showed them missing. It now names `/proc/meminfo` and
  `/proc/pressure/memory` on Linux and `sysctl` and `vm_stat` on macOS.
* `@ram_revamped_popup_key` could not be turned off: an empty value fell back
  to `M`, so the popup always claimed a prefix key. Setting it to `off` now
  binds nothing, and the default stays `M`.
* The top process name from `ps`, which any user on the machine controls,
  reached the status line as a tmux format, so a process named `#(...)` ran a
  command. Every `#` in the name is now doubled before tmux sees it.
* `#{ram_pressure}` on macOS reported the free-memory percent from
  `memory_pressure`, which tracked free memory rather than pressure and read
  higher as memory freed. It now reports the wired-plus-compressed share of
  memory from `vm_stat`, the unreclaimable and compressed pages that Activity
  Monitor and iStat track, so a higher number means more pressure, matching the
  Linux PSI reading. The default `nerd` glyph for the metric is now `U+F0F86`.
* In options mode, running the entry point a second time, as two overlapping
  config reloads do, found no placeholders left in the status line and
  published nothing, which froze every value. A metric whose option read is
  already on the status line now counts as used.
* A comma-decimal locale such as pt_BR printed sizes as `1,5`. The
  formatters now run under the C locale.

## [1.3.0] - 2026-06-29

### Added

* History sparkline `#{ram_graph}` and trend arrow `#{ram_trend}`, backed by a
  bounded ring buffer stored in a tmux user-option rather than a temp file.
* Absolute used over total `#{ram_absolute}` with auto-scaling units.
* Top memory process `#{ram_top_process}`.
* Commit ratio `#{ram_commit}` and reclaimable cache figure `#{ram_reclaimable}`
  on Linux for early OOM and cache-pressure context.
* Swap-active warning icon and color, `#{ram_swap_icon}` and `#{ram_swap_color}`.
* Glyph-free `#{ram_text}` line for screen readers and no-Nerd-Font terminals.
* Detail popup on `prefix + M` that opens a memory monitor through a mockable
  tmux seam, with a window fallback on tmux older than 3.2.
* `doctor` subcommand reporting the detected platform, sources, and tools.

## [1.2.1] - 2026-06-23

### Changed

* Reviewed the upstream `tmux-plugins/tmux-cpu` memory issues and pull requests.
  Confirmed `#{ram_percentage}` and `#{ram_breakdown}` cover the used and total
  reporting (#101), that memory is read from `/proc/meminfo` directly rather than
  parsing `free` so the GNU and BSD output difference cannot bite (#84), and that
  swap reporting is already shipped (PR #68). Load average lives in the companion
  `tmux-cpu-revamped` plugin via `#{cpu_load}`.

## [1.2.0] - 2026-06-20

### Added

* Memory-pressure placeholder `#{ram_pressure}`. On Linux it reads the
  `some avg10` value from `/proc/pressure/memory`; on macOS it reads the free
  percent from the native `memory_pressure` tool.

## [1.1.0] - 2026-06-20

### Added

* Available-memory placeholder `#{ram_available}` and swap-usage placeholder
  `#{ram_swap}`.
* Memory breakdown placeholder `#{ram_breakdown}` (wired, compressed, inactive,
  free) from vm_stat on macOS and /proc/meminfo on Linux.
* macOS swap via `sysctl vm.swapusage`, Linux swap via `/proc/meminfo`.

## [1.0.0] - 2026-06-19

### Added

* RAM usage placeholders: `#{ram_percentage}`, `#{ram_icon}`,
  `#{ram_fg_color}`, `#{ram_bg_color}`.
* Non-blocking design: usage is computed in a background worker and read from a
  tmux user-option, with no temp files.
* macOS usage from `vm_stat`, Linux usage from `/proc/meminfo`.
* Configurable thresholds, icons, colors, and format string.
