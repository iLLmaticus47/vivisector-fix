@echo off
setlocal
echo Building VivisectorFix d3d9.dll (32-bit x86)...
gcc -shared -O2 -Wall -Wextra -static-libgcc src\d3d9_proxy.c src\d3d9_proxy.def -o ..\d3d9.dll -lwinmm -lgdi32 -luser32 -Wl,--enable-stdcall-fixup
if errorlevel 1 (
    echo BUILD FAILED!
    exit /b 1
)
copy /Y ..\d3d9.dll d3d9.dll >nul
copy /Y vivisector_fix.ini ..\vivisector_fix.ini >nul
echo BUILD SUCCEEDED: ..\d3d9.dll and vivisector_fix\d3d9.dll
endlocal
