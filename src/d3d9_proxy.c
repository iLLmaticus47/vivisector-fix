/*
 * vivisector-fix: D3D9 proxy DLL for Vivisector: Beast Within (v1.02 / Patch 1.1)
 *
 * Non-destructive Direct3D 9 proxy (no changes to Vivisector.exe on disk).
 * Hooks real IDirect3D9 / IDirect3DDevice9 vtable slots directly for full compatibility
 * with d3dx9_24.dll, modern GPU drivers, and overlays.
 *
 * Fixes:
 *   1. FixAnisotropicMagFilter (default: 1)
 *      Vivisector.exe (0x00432ab0) sets D3DSAMP_MAGFILTER = D3DTEXF_ANISOTROPIC (3)
 *      alongside D3DSAMP_MINFILTER when r.anisotropic > 1. Modern D3D9 drivers reject
 *      anisotropic magnification in ValidateDevice()/ValidateTechnique() with
 *      D3DERR_CONFLICTINGTEXTUREFILTER (0x88760822), breaking 25 fixed-function HLSL .fx
 *      shaders (brokentv.fx, skin_shadow.fx, noshadow.fx, glow_fog.fx, effect01.fx, etc.).
 *      Clamping MAGFILTER to D3DTEXF_LINEAR (2) restores all 111/111 shaders while
 *      preserving full 16x Anisotropic Filtering on MINFILTER.
 *
 *   2. FixShaderValidation (default: 1)
 *      Prevents modern D3D9 drivers from rejecting legacy fixed-function .fx techniques
 *      during ID3DXEffect::ValidateTechnique() due to leftover loading-screen device states.
 *
 *   3. MaxFPS (default: 120)
 *      Hybrid QPC + Sleep(1) + short spin-wait frame limiter inside IDirect3DDevice9::Present.
 *      Prevents 500+ FPS GPU coil whine and Newton Physics / delta_t micro-step instability.
 *
 *   4. Force32BitBackBuffer (default: 1)
 *      Upgrades 16-bit D3DFMT_R5G6B5 / D3DFMT_X1R5G5B5 requests (from default @r.32bitmode = 0)
 *      to 32-bit D3DFMT_X8R8G8B8 for cleaner color and better Windows 10/11 compatibility.
 *
 *   5. ForceVSync (default: 0)
 *      0 = game default, 1 = force VSync ON, -1 = force VSync OFF.
 *
 *   6. BorderlessWindowed (default: 0)
 *      Optional borderless fullscreen mode (WS_POPUP windowed at backbuffer/desktop size)
 *      for instant Alt+Tab without D3DERR_DEVICELOST.
 *
 *   7. FixInitialAspectRatio (default: 1)
 *      Runtime-patches Vivisector.exe's hardcoded 4:3 constant (1.3333f @ 0x004f885c, verified
 *      by exact byte signature before patching) to match the actual backbuffer aspect ratio
 *      (width / height) so initial projection has 1:1 square pixels before scripts take over.
 */

#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <mmsystem.h>
#include <stdio.h>
#include <stdarg.h>
#include <stdint.h>

#define D3DSAMP_MAGFILTER          5
#define D3DTEXF_LINEAR             2
#define D3DTEXF_ANISOTROPIC        3

#define D3DFMT_X8R8G8B8            22
#define D3DFMT_R5G6B5              23
#define D3DFMT_X1R5G5B5            24

#define D3DPRESENT_INTERVAL_ONE        0x00000001u
#define D3DPRESENT_INTERVAL_IMMEDIATE  0x80000000u

typedef struct {
    UINT  BackBufferWidth;
    UINT  BackBufferHeight;
    UINT  BackBufferFormat;
    UINT  BackBufferCount;
    UINT  MultiSampleType;
    DWORD MultiSampleQuality;
    UINT  SwapEffect;
    HWND  hDeviceWindow;
    BOOL  Windowed;
    BOOL  EnableAutoDepthStencil;
    UINT  AutoDepthStencilFormat;
    DWORD Flags;
    UINT  FullScreen_RefreshRateInHz;
    UINT  PresentationInterval;
} D3DPP;

typedef void*   (WINAPI *PFN_Direct3DCreate9)(UINT);
typedef HRESULT (WINAPI *PFN_Direct3DCreate9Ex)(UINT, void**);
typedef int     (WINAPI *PFN_D3DPERF_BeginEvent)(DWORD, LPCWSTR);
typedef int     (WINAPI *PFN_D3DPERF_EndEvent)(void);
typedef void    (WINAPI *PFN_D3DPERF_SetMarker)(DWORD, LPCWSTR);
typedef void    (WINAPI *PFN_D3DPERF_SetRegion)(DWORD, LPCWSTR);
typedef BOOL    (WINAPI *PFN_D3DPERF_QueryRepeatFrame)(void);
typedef void    (WINAPI *PFN_D3DPERF_SetOptions)(DWORD);
typedef DWORD   (WINAPI *PFN_D3DPERF_GetStatus)(void);

typedef HRESULT (WINAPI *PFN_CreateDevice)(
    void* pThis, UINT Adapter, UINT DeviceType, HWND hFocusWindow,
    DWORD BehaviorFlags, D3DPP* pPP, void** ppReturnedDeviceInterface);

typedef HRESULT (WINAPI *PFN_Reset)(void* pThis, D3DPP* pPP);
typedef HRESULT (WINAPI *PFN_Present)(void* pThis, const RECT* pSrc, const RECT* pDst, HWND hDst, const void* pDirty);
typedef HRESULT (WINAPI *PFN_GetTSS)(void* pThis, DWORD Stage, DWORD Type, DWORD* pValue);
typedef HRESULT (WINAPI *PFN_GetSamplerState)(void* pThis, DWORD Sampler, DWORD Type, DWORD* pValue);
typedef HRESULT (WINAPI *PFN_SetSamplerState)(void* pThis, DWORD Sampler, DWORD Type, DWORD Value);
typedef HRESULT (WINAPI *PFN_ValidateDevice)(void* pThis, DWORD* pNumPasses);
typedef HRESULT (WINAPI *PFN_GetPixelShader)(void* pThis, void** ppShader);
typedef ULONG   (WINAPI *PFN_ComRelease)(void* pThis);

/* Configuration loaded from vivisector_fix.ini */
typedef struct {
    int fixAnisoMagFilter;
    int fixShaderValidation;
    int force32BitBackBuffer;
    int forceVSync;
    int borderlessWindowed;
    int fixInitialAspectRatio;
    int maxFPS;
    int enableLog;
} FixConfig;

static FixConfig g_cfg = { 1, 1, 1, 0, 0, 1, 120, 1 };

static HMODULE g_realD3D9 = NULL;
static CRITICAL_SECTION g_lock;
static BOOL g_lockInit = FALSE;
static BOOL g_timerBoosted = FALSE;

static PFN_Direct3DCreate9         g_origDirect3DCreate9   = NULL;
static PFN_Direct3DCreate9Ex       g_origDirect3DCreate9Ex = NULL;
static PFN_D3DPERF_BeginEvent      g_origBeginEvent        = NULL;
static PFN_D3DPERF_EndEvent        g_origEndEvent          = NULL;
static PFN_D3DPERF_SetMarker       g_origSetMarker         = NULL;
static PFN_D3DPERF_SetRegion       g_origSetRegion         = NULL;
static PFN_D3DPERF_QueryRepeatFrame g_origQueryRepeatFrame = NULL;
static PFN_D3DPERF_SetOptions      g_origSetOptions        = NULL;
static PFN_D3DPERF_GetStatus       g_origGetStatus         = NULL;

static PFN_CreateDevice    g_origCreateDevice    = NULL;
static PFN_Reset           g_origReset           = NULL;
static PFN_Present         g_origPresent         = NULL;
static PFN_SetSamplerState g_origSetSamplerState = NULL;
static PFN_ValidateDevice  g_origValidateDevice  = NULL;

static LONG g_magFilterFixCount = 0;
static LONG g_valDevFixCount = 0;
static LARGE_INTEGER g_qpcFreq = {0};
static LARGE_INTEGER g_lastPresent = {0};
static BOOL g_aspectPatched = FALSE;

static void LogMsg(const char* fmt, ...) {
    if (!g_cfg.enableLog) return;
    FILE* f = fopen("vivisector_fix.log", "a");
    if (!f) return;
    va_list ap;
    va_start(ap, fmt);
    vfprintf(f, fmt, ap);
    fprintf(f, "\n");
    va_end(ap);
    fclose(f);
}

static void LoadConfig(void) {
    const char* ini = ".\\vivisector_fix.ini";
    g_cfg.enableLog             = GetPrivateProfileIntA("Logging",     "EnableLog",               1,   ini);
    g_cfg.fixAnisoMagFilter     = GetPrivateProfileIntA("Graphics",    "FixAnisotropicMagFilter", 1,   ini);
    g_cfg.fixShaderValidation   = GetPrivateProfileIntA("Graphics",    "FixShaderValidation",     1,   ini);
    g_cfg.force32BitBackBuffer  = GetPrivateProfileIntA("Graphics",    "Force32BitBackBuffer",    1,   ini);
    g_cfg.forceVSync            = (int)GetPrivateProfileIntA("Graphics", "ForceVSync",            0,   ini);
    g_cfg.borderlessWindowed    = GetPrivateProfileIntA("Graphics",    "BorderlessWindowed",      0,   ini);
    g_cfg.fixInitialAspectRatio = GetPrivateProfileIntA("Graphics",    "FixInitialAspectRatio",   1,   ini);
    g_cfg.maxFPS                = GetPrivateProfileIntA("Performance", "MaxFPS",                  120, ini);
    if (g_cfg.maxFPS < 0) g_cfg.maxFPS = 0;
    if (g_cfg.maxFPS > 1000) g_cfg.maxFPS = 1000;
}

static BOOL EnsureRealD3D9(void) {
    if (g_realD3D9) return TRUE;
    EnterCriticalSection(&g_lock);
    if (!g_realD3D9) {
        char sysPath[MAX_PATH];
        UINT len = GetSystemDirectoryA(sysPath, MAX_PATH);
        if (len > 0 && len < MAX_PATH - 12) {
            lstrcatA(sysPath, "\\d3d9.dll");
            g_realD3D9 = LoadLibraryA(sysPath);
        }
        if (g_realD3D9) {
            g_origDirect3DCreate9   = (PFN_Direct3DCreate9)GetProcAddress(g_realD3D9, "Direct3DCreate9");
            g_origDirect3DCreate9Ex = (PFN_Direct3DCreate9Ex)GetProcAddress(g_realD3D9, "Direct3DCreate9Ex");
            g_origBeginEvent        = (PFN_D3DPERF_BeginEvent)GetProcAddress(g_realD3D9, "D3DPERF_BeginEvent");
            g_origEndEvent          = (PFN_D3DPERF_EndEvent)GetProcAddress(g_realD3D9, "D3DPERF_EndEvent");
            g_origSetMarker         = (PFN_D3DPERF_SetMarker)GetProcAddress(g_realD3D9, "D3DPERF_SetMarker");
            g_origSetRegion         = (PFN_D3DPERF_SetRegion)GetProcAddress(g_realD3D9, "D3DPERF_SetRegion");
            g_origQueryRepeatFrame  = (PFN_D3DPERF_QueryRepeatFrame)GetProcAddress(g_realD3D9, "D3DPERF_QueryRepeatFrame");
            g_origSetOptions        = (PFN_D3DPERF_SetOptions)GetProcAddress(g_realD3D9, "D3DPERF_SetOptions");
            g_origGetStatus         = (PFN_D3DPERF_GetStatus)GetProcAddress(g_realD3D9, "D3DPERF_GetStatus");
            LogMsg("[VivisectorFix] Loaded system d3d9.dll from %s", sysPath);
        } else {
            LogMsg("[VivisectorFix] ERROR: Failed to load system d3d9.dll (%lu)", GetLastError());
        }
    }
    LeaveCriticalSection(&g_lock);
    return g_realD3D9 != NULL;
}

static BOOL PatchVtableSlot(void* comObj, int slotIndex, void* hookFn, void** outOrig) {
    if (!comObj) return FALSE;
    void** vtbl = *(void***)comObj;
    if (!vtbl) return FALSE;
    if (vtbl[slotIndex] == hookFn) return TRUE;

    DWORD oldProt = 0;
    if (!VirtualProtect(&vtbl[slotIndex], sizeof(void*), PAGE_EXECUTE_READWRITE, &oldProt)) {
        LogMsg("[VivisectorFix] VirtualProtect failed on vtbl[%d]: err=%lu", slotIndex, GetLastError());
        return FALSE;
    }
    if (outOrig && vtbl[slotIndex] != hookFn) {
        *outOrig = vtbl[slotIndex];
    }
    vtbl[slotIndex] = hookFn;
    VirtualProtect(&vtbl[slotIndex], sizeof(void*), oldProt, &oldProt);
    return TRUE;
}

/* Safely patch Vivisector.exe's hardcoded 1.3333f @ 0x004f885c after checking exact signature */
static void ApplyInitialAspectPatch(UINT width, UINT height) {
    if (!g_cfg.fixInitialAspectRatio || width == 0 || height == 0) return;

    HMODULE hMain = GetModuleHandleA(NULL);
    if ((uintptr_t)hMain != 0x00400000u) return;

    MEMORY_BASIC_INFORMATION mbi;
    if (VirtualQuery((LPCVOID)0x004f885cu, &mbi, sizeof(mbi)) == 0 || mbi.State != MEM_COMMIT) {
        return;
    }
    if ((mbi.Protect & (PAGE_READONLY | PAGE_READWRITE | PAGE_EXECUTE_READ | PAGE_EXECUTE_READWRITE)) == 0) {
        return;
    }

    volatile uint32_t* pConst = (volatile uint32_t*)0x004f885cu;
    volatile uint32_t* pNext  = (volatile uint32_t*)0x004f8860u;

    /* Verify exact Vivisector.exe v1.02 signature: 1.3333f (0x3faaa993) followed by 1.25f (0x3fa00000) */
    if (!g_aspectPatched && (*pConst != 0x3faaa993u || *pNext != 0x3fa00000u)) {
        return;
    }

    float aspect = (float)width / (float)height;
    DWORD oldProt = 0;
    if (VirtualProtect((void*)pConst, sizeof(float), PAGE_READWRITE, &oldProt)) {
        *(volatile float*)pConst = aspect;
        VirtualProtect((void*)pConst, sizeof(float), oldProt, &oldProt);
        g_aspectPatched = TRUE;
        LogMsg("[VivisectorFix] Updated initial aspect constant @ 0x004f885c to %.6f (%ux%u)", aspect, width, height);
    }
}

static void AdjustPresentParams(D3DPP* pPP, HWND hFocusWindow, const char* caller) {
    if (!pPP) return;

    if (g_cfg.force32BitBackBuffer &&
        (pPP->BackBufferFormat == D3DFMT_R5G6B5 || pPP->BackBufferFormat == D3DFMT_X1R5G5B5)) {
        LogMsg("[VivisectorFix] %s: Upgraded 16-bit BackBufferFormat (%u) -> 32-bit X8R8G8B8", caller, pPP->BackBufferFormat);
        pPP->BackBufferFormat = D3DFMT_X8R8G8B8;
    }

    if (g_cfg.forceVSync > 0) {
        pPP->PresentationInterval = D3DPRESENT_INTERVAL_ONE;
    } else if (g_cfg.forceVSync < 0) {
        pPP->PresentationInterval = D3DPRESENT_INTERVAL_IMMEDIATE;
    }

    if (g_cfg.borderlessWindowed && !pPP->Windowed) {
        HWND hwnd = pPP->hDeviceWindow ? pPP->hDeviceWindow : hFocusWindow;
        UINT w = pPP->BackBufferWidth;
        UINT h = pPP->BackBufferHeight;
        if (w == 0 || h == 0) {
            w = (UINT)GetSystemMetrics(SM_CXSCREEN);
            h = (UINT)GetSystemMetrics(SM_CYSCREEN);
        }
        pPP->Windowed = TRUE;
        pPP->FullScreen_RefreshRateInHz = 0;
        if (hwnd) {
            LONG style = GetWindowLongA(hwnd, GWL_STYLE);
            style &= ~(WS_CAPTION | WS_THICKFRAME | WS_MINIMIZEBOX | WS_MAXIMIZEBOX | WS_SYSMENU);
            style |= WS_POPUP;
            SetWindowLongA(hwnd, GWL_STYLE, style);
            SetWindowPos(hwnd, HWND_TOP, 0, 0, (int)w, (int)h, SWP_FRAMECHANGED | SWP_SHOWWINDOW);
        }
        LogMsg("[VivisectorFix] %s: Applied BorderlessWindowed (%ux%u)", caller, w, h);
    }

    ApplyInitialAspectPatch(pPP->BackBufferWidth, pPP->BackBufferHeight);
}

static HRESULT WINAPI Hooked_SetSamplerState(void* pThis, DWORD Sampler, DWORD Type, DWORD Value) {
    if (g_cfg.fixAnisoMagFilter && Type == D3DSAMP_MAGFILTER && Value == D3DTEXF_ANISOTROPIC) {
        Value = D3DTEXF_LINEAR;
        LONG n = InterlockedIncrement(&g_magFilterFixCount);
        if (n == 1) {
            LogMsg("[VivisectorFix] Sanitized D3DSAMP_MAGFILTER: ANISOTROPIC -> LINEAR (fixes 25 .fx shaders)");
        }
    }
    return g_origSetSamplerState(pThis, Sampler, Type, Value);
}

static HRESULT WINAPI Hooked_ValidateDevice(void* pThis, DWORD* pNumPasses) {
    HRESULT hr = g_origValidateDevice(pThis, pNumPasses);
    if (SUCCEEDED(hr) || !g_cfg.fixShaderValidation) {
        return hr;
    }

    /*
     * Vivisector.exe never calls ValidateDevice directly; only d3dx9_24.dll calls it
     * inside ID3DXEffect::ValidateTechnique during effect loading. On modern D3D9 drivers,
     * legacy fixed-function techniques (brokentv.fx, default.fx, noshadow.fx, effect01.fx,
     * skin_shadow.fx, wavesZXYY.fx, etc.) fail ValidateDevice due to leftover loading-screen
     * device states (0x80004005 / 0x88760822). Every shader in Vivisector is vs_1_1..ps_3_0
     * or fixed-function, so overriding ValidateDevice failures restores all 111/111 shaders.
     */
    LONG n = InterlockedIncrement(&g_valDevFixCount);
    if (n <= 5) {
        void** vtbl = *(void***)pThis;
        void* ps = NULL;
        DWORD mag0 = 0, cop0 = 0, cop1 = 0;
        if (vtbl && vtbl[108]) {
            if (SUCCEEDED(((PFN_GetPixelShader)vtbl[108])(pThis, &ps)) && ps != NULL) {
                void** psVtbl = *(void***)ps;
                if (psVtbl && psVtbl[2]) ((PFN_ComRelease)psVtbl[2])(ps);
            }
        }
        if (vtbl && vtbl[68]) ((PFN_GetSamplerState)vtbl[68])(pThis, 0, D3DSAMP_MAGFILTER, &mag0);
        if (vtbl && vtbl[66]) {
            ((PFN_GetTSS)vtbl[66])(pThis, 0, 1, &cop0);
            ((PFN_GetTSS)vtbl[66])(pThis, 1, 1, &cop1);
        }
        LogMsg("[VivisectorFix] ValidateDevice override #%ld (orig hr=0x%08lx ps=%p mag0=%lu cop0=%lu cop1=%lu)",
               n, (unsigned long)hr, ps, mag0, cop0, cop1);
    }

    if (pNumPasses) *pNumPasses = 1;
    return S_OK;
}

static HRESULT WINAPI Hooked_Present(void* pThis, const RECT* pSrc, const RECT* pDst, HWND hDst, const void* pDirty);

static HRESULT WINAPI Hooked_Reset(void* pThis, D3DPP* pPP) {
    AdjustPresentParams(pPP, NULL, "Reset");
    HRESULT hr = g_origReset(pThis, pPP);
    if (SUCCEEDED(hr)) {
        EnterCriticalSection(&g_lock);
        PatchVtableSlot(pThis, 16, (void*)Hooked_Reset, (void**)&g_origReset);
        PatchVtableSlot(pThis, 17, (void*)Hooked_Present, (void**)&g_origPresent);
        PatchVtableSlot(pThis, 69, (void*)Hooked_SetSamplerState, (void**)&g_origSetSamplerState);
        PatchVtableSlot(pThis, 70, (void*)Hooked_ValidateDevice, (void**)&g_origValidateDevice);
        LeaveCriticalSection(&g_lock);
        g_lastPresent.QuadPart = 0;
    }
    return hr;
}

static HRESULT WINAPI Hooked_Present(void* pThis, const RECT* pSrc, const RECT* pDst, HWND hDst, const void* pDirty) {
    HRESULT hr = g_origPresent(pThis, pSrc, pDst, hDst, pDirty);

    if (g_cfg.maxFPS > 0 && g_qpcFreq.QuadPart > 0) {
        LARGE_INTEGER now;
        QueryPerformanceCounter(&now);
        if (g_lastPresent.QuadPart != 0) {
            double targetTicks = (double)g_qpcFreq.QuadPart / (double)g_cfg.maxFPS;
            LONGLONG deadline = g_lastPresent.QuadPart + (LONGLONG)targetTicks;
            LONGLONG twoMsTicks = g_qpcFreq.QuadPart / 500; /* 2 ms */

            while (now.QuadPart < deadline) {
                if (deadline - now.QuadPart > twoMsTicks) {
                    Sleep(1);
                } else {
                    __asm__ __volatile__("pause");
                }
                QueryPerformanceCounter(&now);
            }
            /* Prevent drift accumulation if frame took longer than budget */
            if (now.QuadPart - deadline > (LONGLONG)targetTicks) {
                g_lastPresent = now;
            } else {
                g_lastPresent.QuadPart = deadline;
            }
        } else {
            g_lastPresent = now;
        }
    }

    return hr;
}

static HRESULT WINAPI Hooked_CreateDevice(
    void* pThis, UINT Adapter, UINT DeviceType, HWND hFocusWindow,
    DWORD BehaviorFlags, D3DPP* pPP, void** ppReturnedDeviceInterface)
{
    D3DPP localPP;
    D3DPP* usePP = pPP;
    if (pPP) {
        localPP = *pPP;
        AdjustPresentParams(&localPP, hFocusWindow, "CreateDevice");
        usePP = &localPP;
    }

    HRESULT hr = g_origCreateDevice(
        pThis, Adapter, DeviceType, hFocusWindow, BehaviorFlags,
        usePP, ppReturnedDeviceInterface);

    if (FAILED(hr) && pPP && usePP != pPP) {
        LogMsg("[VivisectorFix] CreateDevice with adjusted PP failed (0x%08lx), retrying original PP", (unsigned long)hr);
        hr = g_origCreateDevice(
            pThis, Adapter, DeviceType, hFocusWindow, BehaviorFlags,
            pPP, ppReturnedDeviceInterface);
    }

    if (SUCCEEDED(hr) && ppReturnedDeviceInterface && *ppReturnedDeviceInterface) {
        EnterCriticalSection(&g_lock);
        if (PatchVtableSlot(*ppReturnedDeviceInterface, 16, (void*)Hooked_Reset, (void**)&g_origReset)) {
            LogMsg("[VivisectorFix] Hooked IDirect3DDevice9::Reset (vtable[16])");
        }
        if (PatchVtableSlot(*ppReturnedDeviceInterface, 17, (void*)Hooked_Present, (void**)&g_origPresent)) {
            LogMsg("[VivisectorFix] Hooked IDirect3DDevice9::Present (vtable[17], MaxFPS=%d)", g_cfg.maxFPS);
        }
        if (PatchVtableSlot(*ppReturnedDeviceInterface, 69, (void*)Hooked_SetSamplerState, (void**)&g_origSetSamplerState)) {
            LogMsg("[VivisectorFix] Hooked IDirect3DDevice9::SetSamplerState (vtable[69])");
        }
        if (PatchVtableSlot(*ppReturnedDeviceInterface, 70, (void*)Hooked_ValidateDevice, (void**)&g_origValidateDevice)) {
            LogMsg("[VivisectorFix] Hooked IDirect3DDevice9::ValidateDevice (vtable[70], FixShaderValidation=%d)", g_cfg.fixShaderValidation);
        }
        LeaveCriticalSection(&g_lock);
        g_lastPresent.QuadPart = 0;
    }
    return hr;
}

__declspec(dllexport) void* WINAPI Proxy_Direct3DCreate9(UINT SDKVersion) {
    if (!EnsureRealD3D9() || !g_origDirect3DCreate9) return NULL;
    void* d3d = g_origDirect3DCreate9(SDKVersion);
    if (d3d) {
        EnterCriticalSection(&g_lock);
        if (PatchVtableSlot(d3d, 16, (void*)Hooked_CreateDevice, (void**)&g_origCreateDevice)) {
            LogMsg("[VivisectorFix] Hooked IDirect3D9::CreateDevice (vtable[16])");
        }
        LeaveCriticalSection(&g_lock);
    }
    return d3d;
}

__declspec(dllexport) HRESULT WINAPI Proxy_Direct3DCreate9Ex(UINT SDKVersion, void** ppD3D) {
    if (!EnsureRealD3D9() || !g_origDirect3DCreate9Ex) return E_FAIL;
    return g_origDirect3DCreate9Ex(SDKVersion, ppD3D);
}

__declspec(dllexport) int WINAPI Proxy_D3DPERF_BeginEvent(DWORD col, LPCWSTR wszName) {
    return (EnsureRealD3D9() && g_origBeginEvent) ? g_origBeginEvent(col, wszName) : 0;
}
__declspec(dllexport) int WINAPI Proxy_D3DPERF_EndEvent(void) {
    return (EnsureRealD3D9() && g_origEndEvent) ? g_origEndEvent() : 0;
}
__declspec(dllexport) void WINAPI Proxy_D3DPERF_SetMarker(DWORD col, LPCWSTR wszName) {
    if (EnsureRealD3D9() && g_origSetMarker) g_origSetMarker(col, wszName);
}
__declspec(dllexport) void WINAPI Proxy_D3DPERF_SetRegion(DWORD col, LPCWSTR wszName) {
    if (EnsureRealD3D9() && g_origSetRegion) g_origSetRegion(col, wszName);
}
__declspec(dllexport) BOOL WINAPI Proxy_D3DPERF_QueryRepeatFrame(void) {
    return (EnsureRealD3D9() && g_origQueryRepeatFrame) ? g_origQueryRepeatFrame() : FALSE;
}
__declspec(dllexport) void WINAPI Proxy_D3DPERF_SetOptions(DWORD dwOptions) {
    if (EnsureRealD3D9() && g_origSetOptions) g_origSetOptions(dwOptions);
}
__declspec(dllexport) DWORD WINAPI Proxy_D3DPERF_GetStatus(void) {
    return (EnsureRealD3D9() && g_origGetStatus) ? g_origGetStatus() : 0;
}

BOOL WINAPI DllMain(HINSTANCE hinstDLL, DWORD fdwReason, LPVOID lpvReserved) {
    (void)lpvReserved;
    if (fdwReason == DLL_PROCESS_ATTACH) {
        DisableThreadLibraryCalls(hinstDLL);
        InitializeCriticalSection(&g_lock);
        g_lockInit = TRUE;
        QueryPerformanceFrequency(&g_qpcFreq);
        LoadConfig();

        if (g_cfg.maxFPS > 0) {
            timeBeginPeriod(1);
            g_timerBoosted = TRUE;
        }

        if (g_cfg.enableLog) {
            FILE* f = fopen("vivisector_fix.log", "w");
            if (f) {
                fprintf(f, "[VivisectorFix] v1.0.2 initialized | AnisoMagFix=%d ShaderValFix=%d Force32Bit=%d VSync=%d Borderless=%d AspectFix=%d MaxFPS=%d\n",
                    g_cfg.fixAnisoMagFilter, g_cfg.fixShaderValidation, g_cfg.force32BitBackBuffer, g_cfg.forceVSync,
                    g_cfg.borderlessWindowed, g_cfg.fixInitialAspectRatio, g_cfg.maxFPS);
                fclose(f);
            }
        }
    } else if (fdwReason == DLL_PROCESS_DETACH) {
        if (g_timerBoosted) {
            timeEndPeriod(1);
            g_timerBoosted = FALSE;
        }
        if (g_lockInit) {
            DeleteCriticalSection(&g_lock);
            g_lockInit = FALSE;
        }
    }
    return TRUE;
}
