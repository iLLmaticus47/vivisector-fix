# Reverse Engineering Notes — *Vivisector: Beast Within*

Technical findings from analyzing the *AtmosFear 2* engine (`Vivisector.exe`, v1.02 / Patch 1.1, compiled Feb 27 2006 with MSVC 7.1).

---

## 1. Executable & Module Architecture

- **Executable:** `Vivisector.exe` (1,482,752 bytes, 32-bit x86 PE, unpacked, unobfuscated)
- **Original PDB path:** `d:\Work\MyProjects\ViViSector\VIVI\REL_D3D9\ViS_D3D9.pdb`
- **PE Header:**
  - `ImageBase`: `0x00400000`
  - `SizeOfImage`: `0x0d9e1000` (~228 MB virtual image; `.data` reserves ~220 MB static BSS)
  - `Characteristics`: `0x010e` (no `IMAGE_FILE_LARGE_ADDRESS_AWARE`)
  - `DllCharacteristics`: `0x0000` (no ASLR)
- **Sections:**
  - `.text`: VMA `0x00401000`, size `0x000ef690` (~980 KB code)
  - `.rdata`: VMA `0x004f1000`, size `0x00011828` (~71 KB strings, constants, IAT)
  - `.data`: VMA `0x00503000`, raw size `0x00003000`
  - `.rsrc`: VMA `0x0dd7d000`
  - `.reloc`: VMA `0x0dd7f000`
- **Engine DLLs:**
  - `d3d9.dll` (imports only `Direct3DCreate9`)
  - `d3dx9_24.dll` (imports `D3DXCreateEffectFromFileA`, `D3DXSaveSurfaceToFileA`)
  - `Newton.dll` (Newton Game Dynamics physics + ragdolls)
  - `A_Soft.dll` / `a_eax.dll` (DirectSound software/EAX audio drivers)
  - `A_Decoder.dll` (Ogg Vorbis stream decoder v2)
  - `binkw32.dll` (Bink video playback)

---

## 2. Mapped Functions & Globals (`Vivisector.exe`)

| Virtual Address | Name / Role | Notes |
| :--- | :--- | :--- |
| `0x004023f0` | `CTimer::Tick()` | Frame timing via `QueryPerformanceCounter` |
| `0x00418400` | `DModel_BooleanCut()` | Flesh-cutting CSG boolean system; logs `model Boolean error %d` at `0x00418499` |
| `0x00432a80` | `CD3D::SetMaxAnisotropy()` | Calls `SetSamplerState(stage, D3DSAMP_MAXANISOTROPY, val)` |
| `0x00432ab0` | `CD3D::SetFilter()` | **BUG:** Sets BOTH `D3DSAMP_MAGFILTER` (`5`) and `D3DSAMP_MINFILTER` (`6`) to `D3DTEXF_ANISOTROPIC` (`3`) |
| `0x00434600` | `CD3D::CreateDevice()` | Creates D3D9 device; selects `D3DFMT_X8R8G8B8` (`0x16`) or `D3DFMT_R5G6B5` (`0x17`) based on `r.32bitmode` |
| `0x00434da0` | `CD3DEffect::Load()` | `D3DXCreateEffectFromFileA` → iterates techniques → `SetTechnique` (`vtbl+0xe8`) → `ValidateTechnique` (`vtbl+0xf0`) |
| `0x00435fb0` | `CPhysics::Init()` | Calls `NewtonCreate` + `NewtonSetMinimumFrameRate(world, 5.0f)` (`0x00435fc6`) |
| `0x00436000` | `CPhysics::Update(dt)` | Calls `NewtonUpdate` (subdivides into two half-steps if `dt` exceeds threshold) |
| `0x0046a690` | `Cmd_VideoMode()` | Hardcoded `v.mode` switch table for 5 `4:3`/`5:4` resolutions (`640×480`..`1600×1200`) |
| `0x00496220` | `BusyWaitMs(ms)` | Active `timeGetTime()` spin-wait |
| `0x00496240` | `SetScreenResolution(sx, sy)` | Computes `video.cx`, `video.cy`, `proj_x = half_sx * 1.25f`, `proj_y = proj_x * (1.3333f * sy / sx)` |
| `0x004a5510` | `WriteShaderConstants()` | Generates `DATA\Scripts\shadersfx\constants.h` (`MAX_BONES`, `MAX_MULTISPRITE`, `MAX_MULTIOBJ`, `FORCED_PS`) |
| `0x004a5f10` | `LoadEffectByName()` | Loads and caches up to 128 `.fx` effects; logs `Loading effect: %s /failure` at `0x004a605e` |
| `0x004b3200` | `InitDefaultEffects()` | Enumerates `data\scripts\shadersfx\*.fx` and loads each via `0x004a67b0` |
| `0x004b6360` | `UploadSector()` | Builds GPU vertex/index buffers per sector; returns `false` on non-renderable/0-face trigger sectors (`res: Uploading sector %s failure`) |

### Key Globals & Constants
- `0x004f885c` (`float`): `1.3333f` (`0x3faaa993`) — hardcoded `4:3` aspect constant in `SetScreenResolution`
- `0x004f8860` (`float`): `1.25f` (`0x3fa00000`) — initial focal length factor
- `0x00fc0c5c` (`int32`): `v.sx` (screen width)
- `0x00fc0c58` (`int32`): `v.sy` (screen height)
- `0x00fc0c54` (`int32`): `video.cx` (`sx / 2`)
- `0x00fc0c50` (`int32`): `video.cy` (`sy / 2`)
- `0x00fc0724` (`int32`): `v.sync`
- `0x011da1ec` (`int32`): `r.forced_ps` (`0..3`)
- `0x09ded1e8` (`float`): `camera.w` (`proj_x`)
- `0x09ded1ec` (`float`): `camera.h` (`proj_y`)

---

## 3. Root Cause Deep-Dive: 25 Failing `.fx` Shaders

1. Out of 111 `.fx` files in `DATA/Scripts/shadersfx/`, exactly 25 use `PixelShader = 0;` (fixed-function pixel pipeline so `DATA/Scripts/description/shaders.cfg` texture stages such as `blend_shadowmap0`, `blend_add`, `blend_replace` run).
2. All 25 compile cleanly (`D3DXCreateEffectFromFileA` returns `S_OK`).
3. When the player has `@r.anisotropic = 16` (any value > 1), `0x00432ab0` sets `D3DSAMP_MAGFILTER = D3DTEXF_ANISOTROPIC (3)`.
4. Inside `CD3DEffect::Load` (`0x00434e3e`), `ID3DXEffect::ValidateTechnique()` calls `IDirect3DDevice9::ValidateDevice()`.
   - For the 86 effects with `PixelShader = compile ps_...`, the fixed-function sampler/stage validator passes (`S_OK`).
   - For the 25 effects with `PixelShader = 0`, `ValidateDevice()` rejects `D3DSAMP_MAGFILTER = D3DTEXF_ANISOTROPIC` with `0x88760822` (`D3DERR_CONFLICTINGTEXTUREFILTER`), causing `CD3DEffect::Load` to release the effect and log `/failure`.
5. Clamping `D3DSAMP_MAGFILTER` to `D3DTEXF_LINEAR (2)` inside `IDirect3DDevice9::SetSamplerState` (and re-hooking the vtable after `IDirect3DDevice9::Reset`, which resets the driver's vtable pointer on modern Windows) makes **all 111 / 111 shaders validate with `S_OK`** while preserving full 16× anisotropic minification filtering.
