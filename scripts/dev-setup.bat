@echo off
setlocal enabledelayedexpansion

echo 🚀 Starting Rust Workspace Development Setup...
echo.

REM 设置颜色（兼容 Windows 终端和传统 CMD）
for /F "tokens=1,2 delims=#" %%a in ('"prompt #$H#$E# & echo on & for %%b in (1) do rem"') do (
  set "DEL=%%a"
)

REM 检查是否支持 ANSI 颜色
where powershell >nul 2>&1
if !errorlevel! equ 0 (
    powershell -Command "Write-Host '✓ ANSI colors supported' -ForegroundColor Green" >nul 2>&1
    if !errorlevel! equ 0 (
        set "ANSI_SUPPORTED=1"
        set "GREEN=[92m"
        set "YELLOW=[93m"
        set "RED=[91m"
        set "BLUE=[94m"
        set "RESET=[0m"
    ) else (
        set "ANSI_SUPPORTED=0"
    )
) else (
    set "ANSI_SUPPORTED=0"
)

REM 如果不支持 ANSI 颜色，使用传统颜色方案
if "!ANSI_SUPPORTED!"=="0" (
    echo [INFO] ANSI colors not supported, using basic formatting
    set "GREEN="
    set "YELLOW="
    set "RED="
    set "BLUE="
    set "RESET="
)

REM 显示带颜色的文本函数
set "COLOR_SCRIPT="
where powershell >nul 2>&1
if !errorlevel! equ 0 (
    set "COLOR_SCRIPT=1"
)

call :color_echo "Project Directory: %CD%" "BLUE"
echo.

REM 检查 Rust 工具链
call :color_echo "📦 检查 Rust 工具链..." "YELLOW"
rustc --version
if !errorlevel! neq 0 goto :rust_error

cargo --version
if !errorlevel! neq 0 goto :rust_error

call :color_echo "✓ Rust toolchain is installed" "GREEN"
echo.

REM 安装开发工具
call :color_echo "🔧 安装开发工具..." "YELLOW"
echo Installing cargo-tree...
cargo install cargo-tree 2>nul
call :color_echo "✓ Development tools ready" "GREEN"
echo.

REM 运行格式检查
call :color_echo "🔍 Running code formatting check..." "YELLOW"
cargo fmt --all -- --check
if !errorlevel! neq 0 (
    call :color_echo "❌ Code formatting check failed" "RED"
    echo Run 'cargo fmt --all' to automatically format your code
    echo.
)
call :color_echo "✓ Formatting check completed" "GREEN"
echo.

REM 运行 Clippy 检查
call :color_echo "🔍 Running Clippy checks..." "YELLOW"
cargo clippy --all-targets --all-features -- -D warnings
if !errorlevel! neq 0 (
    call :color_echo "❌ Clippy checks failed" "RED"
    echo Please fix the warnings above before proceeding
    echo.
) else (
    call :color_echo "✓ Clippy checks passed" "GREEN"
)
echo.

REM 运行测试
call :color_echo "🧪 运行测试..." "YELLOW"
cargo test --workspace
if !errorlevel! neq 0 (
    call :color_echo "❌ Some tests failed" "RED"
    echo.
) else (
    call :color_echo "✓ All tests passed" "GREEN"
)
echo.

REM 最终检查
call :color_echo "📊 Final workspace status..." "YELLOW"
cargo check --workspace
if !errorlevel! neq 0 (
    call :color_echo "⚠ Workspace has compilation errors" "RED"
) else (
    call :color_echo "✓ Workspace compiles successfully" "GREEN"
)

echo.
call :color_echo "=================================" "GREEN"
call :color_echo "✅ Development setup complete!" "GREEN"
call :color_echo "=================================" "GREEN"
echo.
call :color_echo "Useful commands:" "BLUE"
echo - cargo watch -x run    (auto-restart on changes)
echo - cargo clippy          (code quality checks)
echo - cargo test            (run tests)
echo - cargo fmt --all       (format code)
goto :eof

:rust_error
call :color_echo "❌ Rust toolchain not found or not in PATH" "RED"
echo.
echo Please install Rust from: https://rustup.rs/
echo Or make sure Rust binaries are in your PATH
exit /b 1

:color_echo
setlocal
set "TEXT=%~1"
set "COLOR=%~2"

if "!ANSI_SUPPORTED!"=="1" (
    if "!COLOR!"=="GREEN" echo %DEL%!GREEN!!TEXT!%DEL%!RESET!
    if "!COLOR!"=="YELLOW" echo %DEL%!YELLOW!!TEXT!%DEL%!RESET!
    if "!COLOR!"=="RED" echo %DEL%!RED!!TEXT!%DEL%!RESET!
    if "!COLOR!"=="BLUE" echo %DEL%!BLUE!!TEXT!%DEL%!RESET!
) else if defined COLOR_SCRIPT (
    if "!COLOR!"=="GREEN" powershell -Command "Write-Host '!TEXT!' -ForegroundColor Green"
    if "!COLOR!"=="YELLOW" powershell -Command "Write-Host '!TEXT!' -ForegroundColor Yellow"
    if "!COLOR!"=="RED" powershell -Command "Write-Host '!TEXT!' -ForegroundColor Red"
    if "!COLOR!"=="BLUE" powershell -Command "Write-Host '!TEXT!' -ForegroundColor Blue"
) else (
    echo !TEXT!
)
endlocal
goto :eof