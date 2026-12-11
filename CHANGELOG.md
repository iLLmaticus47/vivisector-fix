# Changelog

All fixes and changes for *Vivisector: Beast Within* (v1.02 / Patch 1.1).

## [1.0.3] - 2026-12-12

### Audio & VFX Script Fixes
- **`DATA/Scripts/sounds/Characters_Fire.sndshader` (`Sound_WeaponFire_Sniper`):** Replaced missing `weapon\sniper\sniper4.wav` with randomized `weapon\sniper\Sniper1.wav` / `Sniper2.wav`, restoring firing audio for enemy snipers (`IGuard_Sniper`).
- **`DATA/Scripts/sounds/computers.sndshader` (`Sound_Computer_Single_End_Of_Transmission`):** Fixed missing `single_` filename prefix (`telemetry4_endoftransmission.wav` -> `single_telemetry4_endoftransmission.wav`).
- **`DATA/Scripts/sounds/drm32.sndshader` (`Sound_Boulder_Machine_Stress_Loop`):** Replaced missing `areas\drm32\Boulder\bouldermachinestress1b.wav` with existing `areas\drm32\Boulder\gear_broken_loop2a.wav`.
- **`DATA/Areas/DRM13/Scripts/localgfx.cfg` (`GFX_Wfall_par2.Run`):** Fixed procedure name typo `_call GFX_Wfall_pa2r_Run` -> `_call GFX_Wfall_par2_Run`.

## [1.0.2] - 2026-12-12

### Gameplay & Enemy AI (`DATA/Scripts/game/ch_shots.s`)
- **Fixed Gorilla grenade-launcher firing bug (e.g. DRM 15 dam):** In `Character_Shot` and `Character_Fire`, moved `ctype_Gorilla` ahead of `_call check_attack_aiming`. The engine's `check_attack_aiming` (`Vivisector.exe @ 0x0041cbf0`) enforces a 3D torso dot-product cone (`> 0.86`, ~30.7°) between `object_btors -> object_ftors` and `AttackTarget`, which routinely rejected shots from upright Gorillas firing ballistic mortar arcs (`CalcBombDirection`) from elevated ledges—causing them to play firing animations, sound, and smoke without spawning grenades.

### Engine & Direct3D 9 Proxy (`src/d3d9_proxy.c`)
- **Hardened `ValidateDevice` and multi-device vtable hooking:** Removed the `GetPixelShader() != NULL` gate inside `Hooked_ValidateDevice` so leftover pixel shader state during level reloads cannot bypass `FixShaderValidation=1`, and updated `PatchVtableSlot` to refresh original function pointers if a second device instance uses a distinct vtable.

## [1.0.1] - 2026-12-11

### Engine & Direct3D 9 Proxy (`src/d3d9_proxy.c`, `vivisector_fix.ini`)
- **Added `IDirect3DDevice9::ValidateDevice` (vtable[70]) fix (`FixShaderValidation=1`):** Fixed a remaining case where modern NVIDIA D3D9 drivers still rejected fixed-function (`PixelShader = 0`) `.fx` shaders (`brokentv.fx`, `default.fx`, `noshadow.fx`, `effect01.fx`, `skin_shadow.fx`, etc.) during `ID3DXEffect::ValidateTechnique()` on real level loads due to leftover loading-screen/menu device states (`E_FAIL` / `D3DERR_CONFLICTINGTEXTUREFILTER`). Now logs the original `HRESULT` + sampler/TSS state and allows fixed-function validation to pass while keeping real programmable pixel shader validation intact.
- **Added `CreateDevice` fallback:** If `CreateDevice` fails with modified presentation parameters (e.g. `Force32BitBackBuffer` or `BorderlessWindowed`), automatically retries with the game's original parameters.

## [1.0.0] - 2026-12-11

### Engine & Direct3D 9 Proxy (`src/d3d9_proxy.c`, `vivisector_fix.ini`)
- **Fixed 25 failing HLSL `.fx` shaders:** Hooked `IDirect3DDevice9::SetSamplerState` (vtable[69]) to clamp `D3DSAMP_MAGFILTER` from `D3DTEXF_ANISOTROPIC (3)` to `D3DTEXF_LINEAR (2)` while preserving 16x anisotropic `D3DSAMP_MINFILTER`. Works around `Vivisector.exe @ 0x00432ab0` triggering `D3DERR_CONFLICTINGTEXTUREFILTER (0x88760822)` in `ValidateTechnique()` (`0x00434e3e`). Verified 111/111 shaders pass.
- **Re-hook across `IDirect3DDevice9::Reset` (vtable[16]):** Re-applies present parameter overrides and re-hooks device vtable slots after device resets (`v.restart` / Alt+Tab).
- **Precision FPS limiter (`MaxFPS=120`):** Hybrid `QueryPerformanceCounter` + `Sleep(1)` + `pause` frame limiter in `IDirect3DDevice9::Present` (vtable[17]).
- **32-bit backbuffer upgrade (`Force32BitBackBuffer=1`):** Upgrades 16-bit `D3DFMT_R5G6B5` / `D3DFMT_X1R5G5B5` backbuffers (from default `@r.32bitmode = 0`) to 32-bit `D3DFMT_X8R8G8B8`.
- **Initial aspect ratio fix (`FixInitialAspectRatio=1`):** Runtime-patches `Vivisector.exe @ 0x004f885c` (`1.3333f` -> `width / height`) after verifying committed memory via `VirtualQuery` and exact adjacent float signature (`0x3faaa993`, `0x3fa00000`).
- **Optional `BorderlessWindowed` and `ForceVSync` settings** in `vivisector_fix.ini`.

### Widescreen & Video Options Menu
- **`DATA/Scripts/game/camera.s`:** Switched `extcameramode` and `set_camera_format` from `video.cx` to `min(video.cx, video.cy * 4 / 3)` for true Hor+ widescreen FOV (73.7 deg vertical / 106.3 deg horizontal at `1920x1080`), while keeping `video.cx` in `RestoreCameraZoom` and `RestoreCameraZoom4Mask` so sniper scopes and helmet masks fill the screen width.
- **`DATA/Scripts/menu/menu_options.s`:** Added `1280x720`, `1366x768`, `1600x900`, `1920x1080`, `2560x1440`, and `3840x2160` to the Video Options menu (`menu_state_max = 10`) and updated `Reset_System_Settings` / `Apply_System_Settings` to read/write `@v.sx` and `@v.sy` directly instead of resetting custom resolutions back to `640x480`.
- **`DATA/Scripts/gui/gui.cfg` (line 802):** Added `if (yw < 0) yw = 0` in `TrimToWide` for ultrawide (>16:9) screens.

### Camera & High-FPS Fixes (`DATA/Scripts/game/camera.s`)
- Fixed unreachable reset code in `quake_camera` (`if (quake_time < 0) exit` prevented clearing `camera_ywavefreq` and `camera_ywaveamp` to `0`).
- Replaced framerate-dependent `sqrt(delta_t)/5` decay in `dizzy` and `quake_camera` with linear `delta_t * 1.1`.

### Level, Audio, Texture & Console Script Fixes
- **`DATA/Areas/DRM37/Scripts/game_lab_lev2.cfg` (line 228):** `call real_time_sc_37_2` -> `call realtime_sc_37_2`.
- **`DATA/Areas/DRM37/Scripts/game_lab_lev2.cfg` (line 476):** `dealyedcommand "t.unlock frion_death"` -> `delayedcommand "t.unlock frion_death"`.
- **`DATA/Areas/DRM41/Scripts/switch_sound.cfg` (line 73):** `commnad "amb_state = indoor"` -> `command "amb_state = indoor"`.
- **`DATA/Areas/DRM43/Scripts/gp_zal.cfg` (line 410):** `call ga_setattak3` -> `call ga_setattack3`.
- **`DATA/Areas/DRM43/Scripts/zeppelin.cfg` (line 848):** `call call realtime_sc_43_1_` -> `call realtime_sc_43_1_`.
- **`DATA/Areas/DRM43/Scripts/action.cfg` (lines 1231-1247):** Added missing `procedure close_shluz4` and `procedure open_shluz6` for `ocean:shluz6_1..4`.
- **`DATA/Areas/DRM15/Scripts/plotina.cfg` (line 198):** Commented out leftover debug `command "aaaaaaaaaaaaa"` in `amb_fight`.
- **`DATA/Scripts/sounds/drm31.sndshader` (lines 80, 131-139):** Fixed `stri` -> `description_wav` in `Sound_Train_Steam` and added missing `Sound_Train_Brakes_Short` using `Areas\drm31\train\brakes1..3.wav`.
- **`DATA/Scripts/description/shaders.cfg` (line 2847):** Replaced missing `detail2\det_brick.bmp` in `shader detail_brick` with `detail2\det_big2.bmp`.
- **`DATA/Scripts/init.cfg` (lines 137-138, 146-147):** Commented out obsolete/premature commands (`r.fx`, `r.tnlground`, `gui_show_map`, `unlimited_ammo`).
- **`DATA/Scripts/commands/give.s` & `giveall.s`:** Fixed weapon bitmask typo `65636` -> `65536` (`2^16`) and `unlimited_ammo 1` -> `unlimited_ammo = 1`.
