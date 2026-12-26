# Fluid Dynamics Wallpaper

A Blood-language, Wayland layer-shell wallpaper for Hyprland. It renders an
ambient, stylized velocity field with advected particles and fading directional
trails. Pointer movement adds a decaying ripple impulse when the compositor
delivers pointer events to the background surface.

This is a **stylized particle/velocity-field visualization**, not a
pressure-projected Navier–Stokes solver. The fluid presets are visual models,
not physical simulations.

## Features

- Full-screen `zwlr_layer_shell_v1` Background surfaces.
- One detached process per enabled Hyprland monitor in the default launcher.
- Water, smoke, oil, lava, gases, plasma, subatomic, and custom-blend presets.
- Ambient, Balanced, and Rich density presets; frame-rate cap and detail control.
- JSON configuration with defaults when the file is absent.
- Native settings window with a live preview and Save, Cancel, and Reset actions.
- Headless smoke, wallpaper-preview, and settings-preview modes.

## Build

Requirements are Blood 0.0.22, Clang, Python 3, a Vulkan driver, Wayland/Hyprland,
and the Linux development packages required by `pkg/ui` (Wayland, XCB, xkbcommon,
FreeType, HarfBuzz, and Fontconfig). Native rendering also needs wgpu-native v29.

From this directory, install the official wgpu-native release if needed:

```sh
./install-wgpu.sh
```

The installer uses `curl` and `unzip` and writes to
`$HOME/.local/wgpu-native` by default. Set `WGPU_NATIVE_PREFIX` to use another
prefix; the same variable must be present when building so `wgpu-cc` uses it.

Then run the sequential check, test, and build workflow:

```sh
./build.sh
```

`build.sh` sets `BLOOD_CC` and `BLOOD_TEST_CC` to the included `wgpu-cc` wrapper.
The wrapper works around Blood's package-root header check and the UI package's
GNU C23 inline-assembly requirement. It stages only the public WebGPU headers in
Blood's generated UI package and links against the stable wgpu-native prefix, so
the resulting executable does not depend on a generated-cache rpath.

The equivalent individual commands are:

```sh
export BLOOD_CC="$PWD/wgpu-cc"
export BLOOD_TEST_CC="$PWD/wgpu-cc"
blood check
blood test
blood build fluid_dynamics.main -o ./fluid-dynamics
```

Run Blood commands sequentially: both `blood check` and `blood test` auto-sync
the disk cache.

## Run

```sh
# Discover Hyprland monitors and launch one wallpaper per enabled output.
./fluid-dynamics

# Launch on one zero-based Wayland output index.
./fluid-dynamics --output 0

# Open the native settings GUI (alias: --configure).
./fluid-dynamics --settings

# Headless smoke test (no window).
./fluid-dynamics --headless

# Render a 320x200 wallpaper PNG after warming the simulation.
./fluid-dynamics --preview /tmp/fluid-dynamics.png

# Render the settings GUI to a PNG without opening a desktop window.
./fluid-dynamics --settings-preview /tmp/fluid-settings.png
```

The default launcher requires `hyprctl` in `PATH`. Output indices follow the
order returned by `hyprctl monitors -j`, which is the best available mapping to
Wayland's zero-based registry indices. Multi-monitor launching is implemented,
but only one monitor was available for verification in the development session.

The settings window edits a draft configuration while its animated preview updates.
**Save & close** atomically writes the JSON file and closes the window; **Cancel**
or closing the window discards the draft. **Reset defaults** restores the initial
values without saving until you choose Save. Running wallpaper instances do not
hot-reload settings, so restart the wallpaper after saving to apply them.

## Configuration

Use `./fluid-dynamics --settings` for the GUI, or edit the JSON manually. The
default path is:

```text
${XDG_CONFIG_HOME:-$HOME/.config}/fluid-dynamics/settings.json
```

Create it from the example with:

```sh
mkdir -p "${XDG_CONFIG_HOME:-$HOME/.config}/fluid-dynamics"
cp settings.example.json "${XDG_CONFIG_HOME:-$HOME/.config}/fluid-dynamics/settings.json"
```

Example:

```json
{
  "fluid": "Water",
  "quality": "Ambient",
  "fps": 30,
  "detail": 48,
  "pointer_ripples": true
}
```

| Field | Values | Meaning |
| --- | --- | --- |
| `fluid` | `Water`, `Smoke`, `Oil`, `Lava`, `Gases`, `Plasma`, `Subatomic`, `Custom blend` | Palette, flow speed, and trail character |
| `quality` | `Ambient`, `Balanced`, `Rich` | Scales simulation particle density |
| `fps` | integer; clamped to `1..60` | Maximum redraw/simulation rate |
| `detail` | integer; clamped to `0..256` | Base particle density; higher is more detailed |
| `pointer_ripples` | `true` or `false` | Enables pointer impulse ripples |

Missing fields use the defaults shown above. A missing file uses all defaults;
an invalid JSON file is reported as an error rather than silently ignored.

Pointer ripples are necessarily limited by layer-shell input routing: windows
covering the Background surface can prevent both visibility and pointer delivery.
The wallpaper does not grab keyboard focus or intercept ordinary window input.

## Hyprland autostart

`hyprland-autostart.snippet` contains the requested snippet only. Add it manually
to `~/.config/hypr/hyprland.conf`, adjusting the executable path if necessary:

```hyprland
# Add this line to ~/.config/hypr/hyprland.conf manually.
exec-once = /home/amurru/Projects/playground/fluid-dynamics/fluid-dynamics
```

No Hyprland configuration was modified by this project.
