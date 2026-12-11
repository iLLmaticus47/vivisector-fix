# vivisector-fix

Reverse-engineered bugfix patch and lightweight Direct3D 9 proxy DLL for **Vivisector: Beast Within** (*AtmosFear 2* engine, Action Forms, v1.02 / Patch 1.1).

I disassembled `Vivisector.exe`, audited the unpacked game scripts/shaders/logs, and tracked down both engine-level rendering issues on modern GPUs and original shipped script bugs. Everything is applied cleanly without modifying `Vivisector.exe` on disk.

## What was reverse-engineered and fixed

### Engine & Direct3D 9 (`d3d9.dll` proxy)
- **Fixed all 25 failing HLSL `.fx` shaders (`111/111` now load):**
  - Disassembling `Vivisector.exe` (`0x00432ab0`) revealed that when anisotropic filtering is enabled (`r.anisotropic > 1`), the engine sets `D3DTEXF_ANISOTROPIC (3)` on both `D3DSAMP_MINFILTER` and `D3DSAMP_MAGFILTER`. Modern D3D9 drivers do not support anisotropic magnification filtering, so `IDirect3DDevice9::ValidateDevice()` / `ID3DXEffect::ValidateTechnique()` (`0x00434e3e`) fails with `D3DERR_CONFLICTINGTEXTUREFILTER (0x88760822)` on every fixed-function `.fx` shader (`brokentv.fx`, `skin_shadow.fx`, `noshadow.fx`, `glow_fog.fx`, `effect01.fx`, `wavesZXYY.fx`, `vphong_flat.fx`, `venvmap.fx`, `refl_scroll.fx`, `default*.fx`, `particle.fx`, `sun.fx`, `BumpReflect.fx`, `glow*.fx`, `nolight.fx`, `waves*.fx`).
  - The proxy hooks `IDirect3DDevice9::SetSamplerState` and `IDirect3DDevice9::ValidateDevice` directly via vtable (re-hooked safely across `IDirect3DDevice9::Reset`), clamping `D3DSAMP_MAGFILTER` from `ANISOTROPIC` to `LINEAR` (keeping full 16x anisotropic filtering on `D3DSAMP_MINFILTER`) and preventing false-positive fixed-function `ValidateDevice()` rejections caused by leftover loading-screen states.
- **Precision FPS limiter (`MaxFPS=120`):**
  - Hybrid `QueryPerformanceCounter` + `Sleep(1)` + `pause` spin-wait inside `IDirect3DDevice9::Present`. Stops 500+ FPS coil whine on modern GPUs and prevents Newton Physics / `delta_t` micro-step glitches.
- **32-bit backbuffer upgrade (`Force32BitBackBuffer=1`):**
  - Upgrades 16-bit `D3DFMT_R5G6B5` / `D3DFMT_X1R5G5B5` backbuffer requests (caused by default `@r.32bitmode = 0`) to 32-bit `D3DFMT_X8R8G8B8`.
- **Initial aspect ratio fix (`FixInitialAspectRatio=1`):**
  - Patches the hardcoded `4:3` float constant at `0x004f885c` (`1.3333f`, verified by exact byte signature before patching) in memory to `width / height` so initial projection pixels are 1:1 square before game scripts take over.
- **Optional Borderless Fullscreen & VSync override:**
  - Configurable in `vivisector_fix.ini` (`BorderlessWindowed`, `ForceVSync`).

### Widescreen & Video Options Menu
- **True Hor+ Widescreen FOV (`DATA/Scripts/game/camera.s`):**
  - Replaced `video.cx` scaling with `min(video.cx, video.cy * 4 / 3)` in both `extcameramode` (cutscenes) and `set_camera_format` (gameplay).
  - Keeps the original 73.7 deg vertical FOV and expands horizontal FOV to 106.3 deg on 16:9 (`1920x1080`) instead of `Vert-` cropping. Dynamic crosshair spread (`gui.cfg`) adapts automatically via `current_camera_w`.
  - Intentionally keeps `video.cx` for 3D sniper scopes (`RestoreCameraZoom`) and helmet/underwater masks (`RestoreCameraZoom4Mask`) so they cover the full screen width with no edge gaps.
- **Modern widescreen resolutions in Options -> Video (`DATA/Scripts/menu/menu_options.s`):**
  - Added `1280x720`, `1366x768`, `1600x900`, `1920x1080`, `2560x1440`, and `3840x2160` directly into the in-game resolution picker.
  - Fixed a bug where clicking Apply in Video Options reset custom widescreen resolutions back to `640x480`.
- **Ultrawide letterbox guard (`DATA/Scripts/gui/gui.cfg`):**
  - Added `if (yw < 0) yw = 0` in `TrimToWide` so aspect ratios wider than 16:9 do not produce negative bar heights.

### Camera & High-FPS Script Bugs
- **`DATA/Scripts/game/camera.s`:**
  - Fixed unreachable dead code in `quake_camera` (`if (quake_time < 0) exit` ran before `camera_ywavefreq = 0; camera_ywaveamp = 0;`), which left residual camera shake active after explosions/quakes.
  - Replaced framerate-dependent `sqrt(delta_t)/5` decay in `dizzy` and `quake_camera` with linear `delta_t * 1.1` so camera shake and dizziness last the intended duration at high framerates.

### Original Shipped Level, Audio, Texture & Console Script Bugs
- **`DATA/Areas/DRM37/Scripts/game_lab_lev2.cfg`:** Fixed `dealyedcommand "t.unlock frion_death"` -> `delayedcommand` (previously caused `frion_death` trigger to stay permanently locked after firing once) and `call real_time_sc_37_2` -> `call realtime_sc_37_2`.
- **`DATA/Areas/DRM41/Scripts/switch_sound.cfg`:** Fixed `commnad "amb_state = indoor"` -> `command "amb_state = indoor"`.
- **`DATA/Areas/DRM43/Scripts/gp_zal.cfg`:** Fixed `call ga_setattak3` -> `call ga_setattack3`.
- **`DATA/Areas/DRM43/Scripts/zeppelin.cfg`:** Fixed double `call call realtime_sc_43_1_` -> `call realtime_sc_43_1_`.
- **`DATA/Areas/DRM43/Scripts/action.cfg`:** Added missing `close_shluz4` and `open_shluz6` procedures for the bathyscaphe airlock doors (`ocean:shluz6_1..4`).
- **`DATA/Areas/DRM15/Scripts/plotina.cfg`:** Commented out leftover debug `command "aaaaaaaaaaaaa"`.
- **`DATA/Scripts/sounds/drm31.sndshader`:** Fixed `stri` -> `description_wav` in `Sound_Train_Steam` and added missing `Sound_Train_Brakes_Short` using the existing `Areas\drm31\train\brakes1..3.wav` files.
- **`DATA/Scripts/description/shaders.cfg`:** Replaced missing `detail2\det_brick.bmp` in `shader detail_brick` with existing `detail2\det_big2.bmp`.
- **`DATA/Scripts/init.cfg`:** Commented out obsolete/premature startup commands (`r.fx`, `r.tnlground`, `gui_show_map`, `unlimited_ammo`) that logged `Unknown command` on every launch.
- **`DATA/Scripts/commands/give.s` & `giveall.s`:** Fixed weapon bitmask typo `65636` -> `65536` (`2^16`) and missing `=` in `unlimited_ammo = 1`.

## Installation

1. Build `d3d9.dll` with `build.bat` (or grab it from Releases) and copy `d3d9.dll` + `vivisector_fix.ini` into your *Vivisector: Beast Within* folder next to `Vivisector.exe`.
2. Back up your `DATA/` folder, then copy `patches/DATA/` into the game root folder to apply the script and widescreen menu fixes.
3. Tweak `vivisector_fix.ini` if needed (`MaxFPS`, `BorderlessWindowed`, `ForceVSync`, etc.).

To remove the D3D9 proxy, just delete `d3d9.dll` and `vivisector_fix.ini`.

## Building from source

Requires 32-bit MinGW `gcc` (`Vivisector.exe` is 32-bit x86):

```bat
build.bat
```

The resulting `d3d9.dll` links `libgcc` statically and only depends on standard Windows DLLs (`KERNEL32.dll`, `msvcrt.dll`, `USER32.dll`, `WINMM.dll`).

## Docs & diffs

- [CHANGELOG.md](CHANGELOG.md) — Full list of every fix
- [docs/REVERSE_ENGINEERING.md](docs/REVERSE_ENGINEERING.md) — Engine layout, mapped `Vivisector.exe` addresses, globals, and shader root-cause notes
- [patches/script_fixes.diff](patches/script_fixes.diff) — Exact line diff for all 19 patched script files

## License

Proxy source code, build scripts, and documentation are under the [MIT License](LICENSE). Requires the original game; original game assets remain property of their respective copyright holders.
