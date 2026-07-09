@echo off
setlocal EnableDelayedExpansion
color 0A
title CleanMyPC - Interactive Cleaner

:: ============================================================
::  CleanMyPC.bat - Interactive Windows Cleanup Script
::  Right-click and "Run as Administrator" for full access.
:: ============================================================

echo.
echo  +------------------------------------------------------+
echo  ^|          CleanMyPC - Interactive Cleaner             ^|
echo  ^|    Each step asks before doing anything. Stay safe!  ^|
echo  ^|    Run as Administrator for full access.             ^|
echo  +------------------------------------------------------+
echo.
echo  Press Ctrl+C at any time to abort the whole script.
echo.
pause


:: ============================================================
:: STEP 1 -- Windows Temp Folder
:: ============================================================
echo.
echo  +------------------------------------------------------+
echo  ^| STEP 1 of 15 -- Windows Temp Folder                 ^|
echo  ^| Location: C:\Windows\Temp                           ^|
echo  +------------------------------------------------------+
echo.
echo  WHAT IT IS:
echo    Temporary files created by Windows and system-level
echo    programs (installers, services, drivers, etc).
echo    Windows is supposed to clean these automatically,
echo    but it often doesn't bother.
echo.
echo  WHAT YOU WILL LOSE:
echo    - Leftover junk from old installs and system ops.
echo    - Nothing you actively use day-to-day.
echo.
echo  WHAT YOU WILL NOT LOSE:
echo    - Any personal files or documents.
echo    - Any installed software or settings.
echo    - Files in use right now will be skipped (harmless).
echo.
echo  SAFE TO DELETE? Yes. Windows recreates this folder.
echo.
set /p ans1="  >> Clean Windows Temp folder? (Y/N): "
if /i "!ans1!"=="Y" (
    echo   Deleting...
    del /q /f /s "%WINDIR%\Temp\*" 2>nul
    rd /s /q "%WINDIR%\Temp" 2>nul
    mkdir "%WINDIR%\Temp" 2>nul
    echo   [OK] Windows Temp cleaned.
) else (
    echo   [SKIP] Skipped.
)


:: ============================================================
:: STEP 2 -- User Temp Folder
:: ============================================================
echo.
echo  +------------------------------------------------------+
echo  ^| STEP 2 of 15 -- User Temp Folder                    ^|
echo  +------------------------------------------------------+
echo.
echo  WHAT IT IS:
echo    Temporary files created by programs running under
echo    your user account. Browsers, Office, media players,
echo    and most apps dump scratch files here constantly.
echo.
echo  WHAT YOU WILL LOSE:
echo    - Cached extraction folders from installers you ran.
echo    - Scratch files from apps already closed.
echo    - Preview thumbnails generated on-the-fly.
echo.
echo  WHAT YOU WILL NOT LOSE:
echo    - Documents, downloads, photos, or anything you saved.
echo    - App settings or configurations.
echo    - Files currently locked by a running app are skipped.
echo.
echo  SAFE TO DELETE? Yes. One of the safest things to clean.
echo.
set /p ans2="  >> Clean User Temp folder? (Y/N): "
if /i "!ans2!"=="Y" (
    echo   Deleting...
    del /q /f /s "%TEMP%\*" 2>nul
    echo   [OK] User Temp cleaned.
) else (
    echo   [SKIP] Skipped.
)


:: ============================================================
:: STEP 3 -- Prefetch Files
:: ============================================================
echo.
echo  +------------------------------------------------------+
echo  ^| STEP 3 of 15 -- Prefetch Files                      ^|
echo  ^| Location: C:\Windows\Prefetch                       ^|
echo  +------------------------------------------------------+
echo.
echo  WHAT IT IS:
echo    Windows records which files each program uses at
echo    startup, so it can preload them faster next time.
echo    These .pf files accumulate for every app you have
echo    ever opened, including ones you uninstalled.
echo.
echo  WHAT YOU WILL LOSE:
echo    - The preload cache for all your applications.
echo    - Stale entries from programs you no longer have.
echo.
echo  WHAT YOU WILL NOT LOSE:
echo    - Any programs, files, or settings.
echo    - Windows rebuilds prefetch automatically as you use
echo      your PC. Apps may open slightly slower for a day.
echo.
echo  SAFE TO DELETE? Yes. Fully rebuilt by Windows over time.
echo.
set /p ans3="  >> Clean Prefetch folder? (Y/N): "
if /i "!ans3!"=="Y" (
    del /q /f /s "%WINDIR%\Prefetch\*" 2>nul
    echo   [OK] Prefetch cleaned.
) else (
    echo   [SKIP] Skipped.
)


:: ============================================================
:: STEP 4 -- DNS Cache
:: ============================================================
echo.
echo  +------------------------------------------------------+
echo  ^| STEP 4 of 15 -- DNS Cache                           ^|
echo  +------------------------------------------------------+
echo.
echo  WHAT IT IS:
echo    Windows caches DNS lookups (website name to IP address
echo    conversions) to make browsing faster. Over time this
echo    cache can hold stale or outdated entries that cause
echo    websites to not load properly or redirect incorrectly.
echo.
echo  WHAT YOU WILL LOSE:
echo    - Cached DNS entries (instantly rebuilt as you browse).
echo    - Nothing visible to you at all.
echo.
echo  WHAT YOU WILL NOT LOSE:
echo    - Browsing history, bookmarks, passwords, cookies.
echo    - Internet connection settings.
echo.
echo  SAFE TO FLUSH? Yes. Useful especially after network
echo  issues or if sites are loading the wrong version.
echo.
set /p ans4="  >> Flush DNS cache? (Y/N): "
if /i "!ans4!"=="Y" (
    ipconfig /flushdns > nul
    echo   [OK] DNS cache flushed.
) else (
    echo   [SKIP] Skipped.
)


:: ============================================================
:: STEP 5 -- Recycle Bin
:: ============================================================
echo.
echo  +------------------------------------------------------+
echo  ^| STEP 5 of 15 -- Recycle Bin                         ^|
echo  +------------------------------------------------------+
echo.
echo  WHAT IT IS:
echo    Files you deleted but did not permanently remove.
echo    They still occupy disk space until the bin is emptied.
echo.
echo  WHAT YOU WILL LOSE:
echo    - Everything currently sitting in the Recycle Bin.
echo    - This is PERMANENT. Files cannot be recovered after.
echo.
echo  WHAT YOU WILL NOT LOSE:
echo    - Anything outside the Recycle Bin is untouched.
echo.
echo  SAFE TO DELETE? Only if you are sure you don't need
echo  anything in the bin. Consider opening it to check first.
echo.
set /p ans5="  >> Empty the Recycle Bin? (Y/N): "
if /i "!ans5!"=="Y" (
    PowerShell -NoProfile -Command "Clear-RecycleBin -Force -ErrorAction SilentlyContinue"
    echo   [OK] Recycle Bin emptied.
) else (
    echo   [SKIP] Skipped.
)


:: ============================================================
:: STEP 6 -- Windows Update Cache
:: ============================================================
echo.
echo  +------------------------------------------------------+
echo  ^| STEP 6 of 15 -- Windows Update Download Cache       ^|
echo  ^| Location: C:\Windows\SoftwareDistribution\Download  ^|
echo  +------------------------------------------------------+
echo.
echo  WHAT IT IS:
echo    When Windows downloads updates, it stores them here
echo    before installing. After a successful install these
echo    files are no longer needed but are rarely cleaned up.
echo    This folder can grow to several gigabytes over time.
echo.
echo  WHAT YOU WILL LOSE:
echo    - Cached update packages already installed.
echo    - Partially downloaded updates not yet installed.
echo      Windows will simply re-download them automatically.
echo.
echo  WHAT YOU WILL NOT LOSE:
echo    - Already installed updates. Those are permanent.
echo    - Any personal files or application data.
echo.
echo  SAFE TO DELETE? Yes. Windows Update service is stopped
echo  temporarily, cache cleared, then restarted automatically.
echo.
set /p ans6="  >> Clean Windows Update cache? (Y/N): "
if /i "!ans6!"=="Y" (
    echo   Stopping Windows Update service...
    net stop wuauserv /y > nul 2>&1
    net stop bits /y > nul 2>&1
    rd /s /q "%WINDIR%\SoftwareDistribution\Download" 2>nul
    mkdir "%WINDIR%\SoftwareDistribution\Download" 2>nul
    net start wuauserv > nul 2>&1
    net start bits > nul 2>&1
    echo   [OK] Windows Update cache cleared and service restarted.
) else (
    echo   [SKIP] Skipped.
)


:: ============================================================
:: STEP 7 -- Windows Event Logs
:: ============================================================
echo.
echo  +------------------------------------------------------+
echo  ^| STEP 7 of 15 -- Windows Event Logs                  ^|
echo  +------------------------------------------------------+
echo.
echo  WHAT IT IS:
echo    Windows constantly logs system events: app crashes,
echo    driver errors, login attempts, service starts/stops,
echo    security audits, etc. These .evtx log files can
echo    accumulate gigabytes of data over months of use.
echo.
echo  WHAT YOU WILL LOSE:
echo    - All historical system, application, and security
echo      event logs. You will not be able to review past
echo      errors or warnings from before this cleanup.
echo.
echo  WHAT YOU WILL NOT LOSE:
echo    - New events will be logged immediately after clearing.
echo    - No programs, settings, or files are affected.
echo.
echo  SAFE TO DELETE? Yes, unless you are actively debugging
echo  a system problem and need to review past error logs.
echo.
set /p ans7="  >> Clear all Windows Event Logs? (Y/N): "
if /i "!ans7!"=="Y" (
    for /F "tokens=*" %%G in ('wevtutil.exe el') do (
        wevtutil.exe cl "%%G" 2>nul
    )
    echo   [OK] Event logs cleared.
) else (
    echo   [SKIP] Skipped.
)


:: ============================================================
:: STEP 8 -- Thumbnail Cache
:: ============================================================
echo.
echo  +------------------------------------------------------+
echo  ^| STEP 8 of 15 -- Thumbnail Cache                     ^|
echo  ^| Location: AppData\Local\Microsoft\Windows\Explorer  ^|
echo  +------------------------------------------------------+
echo.
echo  WHAT IT IS:
echo    When you browse folders in Windows Explorer, it
echo    generates small previews (thumbnails) of images,
echo    videos, and documents. These are cached in database
echo    files so they don't have to be regenerated every time.
echo    The cache grows as you browse more files and folders,
echo    and keeps entries for files you already deleted.
echo.
echo  WHAT YOU WILL LOSE:
echo    - Cached thumbnail images. Windows rebuilds them
echo      automatically the next time you open those folders.
echo    - Folders with many images may feel slower to open
echo      for the first time after cleaning.
echo.
echo  WHAT YOU WILL NOT LOSE:
echo    - Your actual photos, videos, and documents are safe.
echo    - Nothing is deleted except the preview database.
echo.
echo  SAFE TO DELETE? Yes. Harmless and fully auto-rebuilt.
echo.
set /p ans8="  >> Delete thumbnail cache? (Y/N): "
if /i "!ans8!"=="Y" (
    del /f /s /q "%LocalAppData%\Microsoft\Windows\Explorer\thumbcache_*.db" 2>nul
    echo   [OK] Thumbnail cache deleted.
) else (
    echo   [SKIP] Skipped.
)


:: ============================================================
:: STEP 9 -- Browser Caches
:: ============================================================
echo.
echo  +------------------------------------------------------+
echo  ^| STEP 9 of 15 -- Browser Caches                      ^|
echo  ^| Covers: Edge, Chrome, Firefox, Opera                ^|
echo  +------------------------------------------------------+
echo.
echo  WHAT IT IS:
echo    Browsers save copies of website assets (images, CSS,
echo    scripts, fonts) so pages load faster on repeat visits.
echo    Over time this cache can grow to hundreds of MB or
echo    even gigabytes if you browse heavily.
echo.
echo  WHAT YOU WILL LOSE:
echo    - Cached website assets. Pages will load slightly
echo      slower on first visit after cleaning, then return
echo      to normal as the cache rebuilds automatically.
echo.
echo  WHAT YOU WILL NOT LOSE:
echo    - Bookmarks, saved passwords, history, extensions,
echo      cookies, and login sessions are NOT touched.
echo    - Only the temporary cache folder is deleted.
echo.
echo  SAFE TO DELETE? Yes. Close all browsers first though,
echo  or files in use will simply be skipped.
echo.
set /p ans9="  >> Clean all browser caches? (Y/N): "
if /i "!ans9!"=="Y" (
    if exist "%LocalAppData%\Microsoft\Edge\User Data\Default\Cache" (
        rd /s /q "%LocalAppData%\Microsoft\Edge\User Data\Default\Cache" 2>nul
        echo   [OK] Edge cache cleared.
    )
    if exist "%LocalAppData%\Google\Chrome\User Data\Default\Cache" (
        rd /s /q "%LocalAppData%\Google\Chrome\User Data\Default\Cache" 2>nul
        echo   [OK] Chrome cache cleared.
    )
    if exist "%AppData%\Mozilla\Firefox\Profiles" (
        for /D %%P in ("%AppData%\Mozilla\Firefox\Profiles\*") do (
            rd /s /q "%%P\cache2" 2>nul
        )
        echo   [OK] Firefox cache cleared.
    )
    if exist "%AppData%\Opera Software\Opera Stable\Cache" (
        rd /s /q "%AppData%\Opera Software\Opera Stable\Cache" 2>nul
        echo   [OK] Opera cache cleared.
    )
) else (
    echo   [SKIP] Skipped.
)


:: ============================================================
:: STEP 10 -- Disk Cleanup (GUI)
:: ============================================================
echo.
echo  +------------------------------------------------------+
echo  ^| STEP 10 of 15 -- Disk Cleanup (Windows built-in)   ^|
echo  ^| Tool: cleanmgr.exe                                  ^|
echo  +------------------------------------------------------+
echo.
echo  WHAT IT IS:
echo    Windows' built-in graphical cleanup utility. It scans
echo    your C: drive and shows categories you can remove:
echo      - Downloaded Program Files
echo      - Temporary Internet Files
echo      - DirectX Shader Cache
echo      - Delivery Optimization Files (Windows Update left)
echo      - Error reporting and feedback files
echo      - Windows.old (previous Windows version backup)
echo.
echo  WHAT YOU WILL LOSE:
echo    - Only what you manually check in the tool.
echo    - "Windows.old" removes the old Windows backup -- only
echo      check that if you are sure you won't roll back your
echo      Windows upgrade. It can be several GB.
echo.
echo  WHAT YOU WILL NOT LOSE:
echo    - Anything you don't check. You are in full control.
echo.
echo  SAFE TO USE? Yes, with care. Read each category before
echo  ticking it. Avoid Windows.old unless you are certain.
echo.
set /p ans10="  >> Open Disk Cleanup? (Y/N): "
if /i "!ans10!"=="Y" (
    start "" cleanmgr.exe /d C:
    echo.
    echo   Disk Cleanup is open. Select categories and click OK.
    echo   Return here when you are done.
    :wait10
    set /p done10="  >> Have you finished in Disk Cleanup? (Y/N): "
    if /i "!done10!"=="N" goto wait10
    echo   [OK] Continuing...
) else (
    echo   [SKIP] Skipped.
)


:: ============================================================
:: STEP 11 -- Storage Sense (Settings GUI)
:: ============================================================
echo.
echo  +------------------------------------------------------+
echo  ^| STEP 11 of 15 -- Storage Sense (Windows Settings)  ^|
echo  ^| Settings - System - Storage                         ^|
echo  +------------------------------------------------------+
echo.
echo  WHAT IT IS:
echo    A modern Windows 10/11 feature that gives a visual
echo    breakdown of what is using your disk space, and lets
echo    you configure automatic cleanup rules. It can:
echo      - Auto-delete temp files on a schedule
echo      - Empty Recycle Bin after X days automatically
echo      - Remove files from Downloads after X days
echo      - Free up cloud-synced OneDrive local copies
echo.
echo  WHAT YOU WILL LOSE:
echo    - Only what you configure or manually trigger.
echo    - WARNING: enabling "Clean up Downloads folder" will
echo      auto-delete files older than your chosen threshold.
echo      Be careful if you store things in Downloads long-term.
echo.
echo  WHAT YOU WILL NOT LOSE:
echo    - Anything you don't explicitly configure or trigger.
echo.
echo  SAFE TO USE? Yes. Review each toggle carefully before
echo  enabling automatic cleanup, especially for Downloads.
echo.
set /p ans11="  >> Open Storage Sense settings? (Y/N): "
if /i "!ans11!"=="Y" (
    start ms-settings:storagesense
    echo.
    echo   Storage Settings is open. Configure or run manually.
    :wait11
    set /p done11="  >> Have you finished in Storage Sense? (Y/N): "
    if /i "!done11!"=="N" goto wait11
    echo   [OK] Continuing...
) else (
    echo   [SKIP] Skipped.
)


:: ============================================================
:: STEP 12 -- Apps and Features (Uninstall)
:: ============================================================
echo.
echo  +------------------------------------------------------+
echo  ^| STEP 12 of 15 -- Apps and Features (Uninstall)     ^|
echo  ^| Settings - Apps - Installed apps                    ^|
echo  +------------------------------------------------------+
echo.
echo  WHAT IT IS:
echo    Opens the Windows list of installed applications so
echo    you can uninstall programs you no longer use.
echo    Bloatware, trial software, old tools, finished games
echo    -- all can be removed to free significant disk space.
echo.
echo  WHAT YOU WILL LOSE:
echo    - Whatever apps you choose to uninstall.
echo    - The app's saves or data may also be removed
echo      depending on the uninstaller (it usually asks).
echo.
echo  WHAT YOU WILL NOT LOSE:
echo    - Anything you don't uninstall.
echo    - Documents, photos, or files outside the app folder.
echo.
echo  SAFE TO USE? Yes. Be sure before you uninstall.
echo  Leave system-level entries alone if you're unsure.
echo.
set /p ans12="  >> Open Apps and Features? (Y/N): "
if /i "!ans12!"=="Y" (
    start ms-settings:appsfeatures
    echo.
    echo   Remove any apps you no longer need.
    :wait12
    set /p done12="  >> Have you finished uninstalling apps? (Y/N): "
    if /i "!done12!"=="N" goto wait12
    echo   [OK] Continuing...
) else (
    echo   [SKIP] Skipped.
)


:: ============================================================
:: STEP 13 -- Startup Programs
:: ============================================================
echo.
echo  +------------------------------------------------------+
echo  ^| STEP 13 of 15 -- Startup Programs (Task Manager)   ^|
echo  +------------------------------------------------------+
echo.
echo  WHAT IT IS:
echo    Programs that automatically launch when Windows starts.
echo    Many apps add themselves to startup without asking
echo    (Spotify, Discord, Steam, OneDrive, Teams, Skype,
echo    various updaters, etc). Each one slows your boot time
echo    and wastes RAM sitting idle in the background.
echo.
echo  WHAT YOU WILL LOSE:
echo    - Automatic background launching of disabled apps.
echo    - You can still open them manually whenever you want.
echo    - Some apps (like antivirus) should stay enabled.
echo.
echo  WHAT YOU WILL NOT LOSE:
echo    - The apps themselves. They are not uninstalled.
echo    - Any data or settings of those apps.
echo.
echo  SAFE TO DISABLE? Yes for most apps. Leave security
echo  software and hardware-related drivers enabled.
echo  When in doubt, search the entry name online first.
echo.
set /p ans13="  >> Open Task Manager Startup tab? (Y/N): "
if /i "!ans13!"=="Y" (
    start "" taskmgr.exe
    echo.
    echo   Go to the 'Startup apps' tab.
    echo   Right-click entries and Disable what you don't need.
    :wait13
    set /p done13="  >> Have you finished in Task Manager? (Y/N): "
    if /i "!done13!"=="N" goto wait13
    echo   [OK] Continuing...
) else (
    echo   [SKIP] Skipped.
)


:: ============================================================
:: STEP 14 -- System File Checker
:: ============================================================
echo.
echo  +------------------------------------------------------+
echo  ^| STEP 14 of 15 -- System File Checker               ^|
echo  ^| Command: sfc /scannow                               ^|
echo  +------------------------------------------------------+
echo.
echo  WHAT IT IS:
echo    A built-in Windows repair tool that scans all protected
echo    system files and replaces corrupted or missing ones
echo    with correct cached versions. Useful if Windows has
echo    been acting strangely: random crashes, errors opening
echo    Settings, broken features, slow behavior.
echo.
echo  WHAT YOU WILL LOSE:
echo    - Nothing. This is a repair scan, not a deletion.
echo    - It only replaces system files that are corrupted.
echo.
echo  WHAT YOU WILL NOT LOSE:
echo    - Personal files, apps, and settings are untouched.
echo.
echo  NOTES:
echo    - Requires Administrator privileges to run properly.
echo    - Takes between 5 and 20 minutes to complete.
echo    - Do not close this window while it runs.
echo    - Full results are saved at: %%WinDir%%\Logs\CBS\CBS.log
echo.
echo  SAFE TO RUN? Yes. Completely safe, just slow.
echo  Only really needed if you suspect file corruption.
echo.
set /p ans14="  >> Run System File Checker? (Y/N): "
if /i "!ans14!"=="Y" (
    echo   Running sfc /scannow -- please wait, do not close...
    sfc /scannow
    echo   [OK] SFC scan complete. Review the output above.
) else (
    echo   [SKIP] Skipped.
)


:: ============================================================
:: STEP 15 -- Developer Caches and NVIDIA Leftovers
:: ============================================================
echo.
echo  +------------------------------------------------------+
echo  ^| STEP 15 of 15 -- Developer Caches + NVIDIA Cleanup  ^|
echo  +------------------------------------------------------+
echo.
echo  WHAT IT IS:
echo    Package managers and dev tools accumulate large caches
echo    of downloaded packages, compiled bytecode, and type
echo    check artifacts that are safe to purge at any time.
echo    This step also cleans NVIDIA shader/driver logs.
echo.
echo    Tools covered (skipped automatically if not installed):
echo      uv          - Python package manager cache
echo      pip         - Python package installer cache
echo      npm         - Node.js package manager cache
echo      pnpm        - Fast Node.js package manager store
echo      Python dirs - __pycache__, .pytest_cache,
echo                    .mypy_cache, .ruff_cache
echo                    (scanned from your current folder)
echo      NVIDIA      - Shader cache, DXCache, driver logs
echo.
echo  WHAT YOU WILL LOSE:
echo    - Cached packages (re-downloaded on next install,
echo      usually fast from the registry/PyPI mirror).
echo    - Compiled Python bytecode (.pyc files in __pycache__).
echo      Python regenerates these on next run automatically.
echo    - Type checker and linter incremental caches.
echo      Tools like mypy/ruff will do a full re-scan once.
echo    - NVIDIA shader caches (rebuilt by games/apps on use).
echo    - Old NVIDIA driver installation log files.
echo.
echo  WHAT YOU WILL NOT LOSE:
echo    - Installed packages in your virtual environments.
echo    - Your source code, projects, or any config files.
echo    - NVIDIA drivers themselves. Only cached/log data.
echo.
echo  SAFE TO DELETE? Yes for all of these. Standard practice
echo  in dev environments. Expect slightly slower first run
echo  of tools/games after cleaning, then back to normal.
echo.
set /p ans15="  >> Clean developer caches and NVIDIA leftovers? (Y/N): "
if /i "!ans15!"=="Y" (

	echo.
	echo   ================================
	echo   PYTHON / UV
	echo   ================================

	where uv >nul 2>&1
	if not errorlevel 1 (
		echo   Cleaning uv cache...
		uv cache clean
	)

	where pip >nul 2>&1
	if not errorlevel 1 (
		echo   Cleaning pip cache...
		pip cache purge
	)

	echo.
	echo   ================================
	echo   NODE / NPM / PNPM
	echo   ================================

	where npm >nul 2>&1
	if not errorlevel 1 (
		echo   Cleaning npm cache...
		call npm cache clean --force
	)

	where pnpm >nul 2>&1
	if not errorlevel 1 (
		echo   Pruning pnpm store...
		call pnpm store prune
	)

	echo.
	echo   ================================
	echo   PYTHON BUILD CACHES
	echo   ================================

	echo   Scanning current directory tree:
	echo   %CD%

	PowerShell -NoProfile -ExecutionPolicy Bypass -Command ^
	"Get-ChildItem -Path . -Recurse -Directory -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -in @('__pycache__','.pytest_cache','.mypy_cache','.ruff_cache','.tox') } | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue"

	echo   [OK] Python caches removed.

	echo.
	echo   ================================
	echo   NODE_MODULES CACHE FILES
	echo   ================================

	PowerShell -NoProfile -ExecutionPolicy Bypass -Command ^
	"Get-ChildItem -Path . -Recurse -Force -ErrorAction SilentlyContinue -Include '*.tsbuildinfo' | Remove-Item -Force -ErrorAction SilentlyContinue"

	echo   [OK] TS build cache removed.

	echo.
	echo   ================================
	echo   NVIDIA SHADER CACHES
	echo   ================================

	for %%D in (
		"%LocalAppData%\NVIDIA\DXCache"
		"%LocalAppData%\NVIDIA\GLCache"
		"%LocalAppData%\NVIDIA Corporation\NV_Cache"
	) do (
		if exist %%D (
			echo   Removing %%D
			rd /s /q %%D 2>nul
		)
	)

	echo.
	echo   ================================
	echo   WINDOWS DIRECTX SHADER CACHE
	echo   ================================

	if exist "%LocalAppData%\D3DSCache" (
		rd /s /q "%LocalAppData%\D3DSCache"
	)

	echo.
	echo   ================================
	echo   CHROME / EDGE GPU CACHE
	echo   ================================

	for %%D in (
		"%LocalAppData%\Google\Chrome\User Data\Default\GPUCache"
		"%LocalAppData%\Google\Chrome\User Data\Default\Code Cache"
		"%LocalAppData%\Microsoft\Edge\User Data\Default\GPUCache"
		"%LocalAppData%\Microsoft\Edge\User Data\Default\Code Cache"
	) do (
		if exist %%D (
			rd /s /q %%D 2>nul
		)
	)

	echo.
	echo   ================================
	echo   TEMP DEV FILES
	echo   ================================

	del /s /f /q "%TEMP%\*.tmp" 2>nul
	del /s /f /q "%TEMP%\*.log" 2>nul

	echo.
	echo   ================================
	echo   DOCKER BUILDKIT CACHE
	echo   ================================

	where docker >nul 2>&1
	if not errorlevel 1 (
		docker builder prune -af
		docker builder prune -af
	)

    echo.
    echo   [OK] Step 15 complete.
	
) else (
    echo   [SKIP] Skipped.
)


:: ============================================================
:: STEP 16 -- Electron / Updater Temporary Files
:: ============================================================

echo.
echo  +------------------------------------------------------+
echo  ^| STEP 16 of 16 -- Electron / Updater Temp Cleanup    ^|
echo  ^| Locations: SquirrelTemp, Temp, updater leftovers    ^|
echo  +------------------------------------------------------+
echo.
echo  WHAT IT IS:
echo    Electron-based applications (VSCode, Discord, Obsidian,
echo    Cursor, Chrome apps, installers, auto-updaters, etc)
echo    constantly create temporary extraction folders and
echo    updater leftovers during installs and updates.
echo.
echo    These files are commonly abandoned after successful
echo    installs and can silently accumulate hundreds of MB
echo    or even several GB over time.
echo.
echo  WHAT YOU WILL LOSE:
echo    - Temporary updater extraction files.
echo    - Old installer leftovers.
echo    - Temporary Electron app update caches.
echo    - Temporary files inside %%TEMP%% not currently in use.
echo.
echo  WHAT YOU WILL NOT LOSE:
echo    - Installed applications.
echo    - Personal files or projects.
echo    - Browser profiles or application settings.
echo    - Locked files currently in use are skipped safely.
echo.
echo  SAFE TO DELETE? Yes. These folders are disposable and
echo  automatically recreated by applications if needed.
echo.
set /p ans16="  >> Clean updater temp folders? (Y/N): "

if /i "!ans16!"=="Y" (

    echo   Cleaning SquirrelTemp...
    if exist "%LocalAppData%\SquirrelTemp" (
        rd /s /q "%LocalAppData%\SquirrelTemp" 2>nul
        echo   [OK] SquirrelTemp cleaned.
    ) else (
        echo   [--] SquirrelTemp not found.
    )

    echo   Cleaning Temp folder...
    rem if exist "%LocalAppData%\Temp" (
    rem     del /f /s /q "%LocalAppData%\Temp\*" 2>nul
	rem 
    rem     for /d %%D in ("%LocalAppData%\Temp\*") do (
    rem         rd /s /q "%%D" 2>nul
    rem     )
	rem 
    rem     echo   [OK] Local Temp cleaned.
    rem ) else (
    rem     echo   [--] Temp folder not found.
    rem )

    echo   Cleaning updater leftovers...

    for %%D in (
        "%LocalAppData%\desktop-updater"
        "%LocalAppData%\obsidian-updater"
        "%LocalAppData%\Opera Software"
    ) do (
        if exist %%D (
            echo     Removing %%D
            rd /s /q %%D 2>nul
        )
    )

    echo.
    echo   [OK] Step 16 complete.

) else (
    echo   [SKIP] Skipped.
)


:: ============================================================
:: STEP 17 -- Electron / Teams Temporary Files
:: ============================================================

echo.
echo  +------------------------------------------------------+
echo  ^| STEP 17 of 17 -- Electron / Teams Temp Cleanup      ^|
echo  ^| SquirrelTemp, updater leftovers, Teams caches       ^|
echo  +------------------------------------------------------+
echo.
echo  WHAT IT IS:
echo    Electron-based applications (VSCode, Cursor, Discord,
echo    Obsidian, Teams, Chrome apps, installers, auto-updaters)
echo    constantly create temporary extraction folders,
echo    updater leftovers, GPU caches, and temp files.
echo.
echo    These files are often abandoned after updates and
echo    silently accumulate hundreds of MB or several GB.
echo.
echo  WHAT YOU WILL LOSE:
echo    - Temporary updater extraction files.
echo    - Old Electron updater leftovers.
echo    - Teams local caches and temp state.
echo    - Disposable temp files not currently in use.
echo.
echo  WHAT YOU WILL NOT LOSE:
echo    - Installed applications.
echo    - Browser profiles.
echo    - Projects or personal files.
echo    - Application settings and accounts.
echo.
echo  SAFE TO DELETE? Yes. Applications recreate these
echo  folders automatically when needed.
echo.

set /p ans17="  >> Clean Electron / Teams temp files? (Y/N): "

if /i "!ans17!"=="Y" (

    echo.
    echo   ================================
    echo   SQUIRREL TEMP
    echo   ================================

    if exist "%LocalAppData%\SquirrelTemp" (
        rd /s /q "%LocalAppData%\SquirrelTemp" 2>nul
        echo   [OK] SquirrelTemp cleaned.
    ) else (
        echo   [--] SquirrelTemp not found.
    )

    echo.
    echo   ================================
    echo   LOCAL TEMP
    echo   ================================

    if exist "%LocalAppData%\Temp" (

        del /f /s /q "%LocalAppData%\Temp\*" 2>nul

        for /d %%D in ("%LocalAppData%\Temp\*") do (
            rd /s /q "%%D" 2>nul
        )

        echo   [OK] Local Temp cleaned.

    ) else (
        echo   [--] Temp folder not found.
    )

    echo.
    echo   ================================
    echo   ELECTRON UPDATERS
    echo   ================================

    for %%D in (
        "%LocalAppData%\desktop-updater"
        "%LocalAppData%\obsidian-updater"
        "%LocalAppData%\Opera Software"
    ) do (
        if exist %%D (
            echo   Removing %%D
            rd /s /q %%D 2>nul
        )
    )

    echo.
    echo   ================================
    echo   MICROSOFT TEAMS CACHE
    echo   ================================

    for %%D in (
        "%LocalAppData%\Packages\MSTeams_8wekyb3d8bbwe\LocalCache"
        "%LocalAppData%\Packages\MSTeams_8wekyb3d8bbwe\TempState"
    ) do (
        if exist %%D (
            echo   Removing %%D
            rd /s /q %%D 2>nul
        )
    )

    echo.
    echo   [OK] Step 17 complete.

) else (
    echo   [SKIP] Skipped.
)

:: ============================================================
:: STEP 18 -- Perfis extras de navegador (SEGURO)
:: ============================================================
echo.
echo  +------------------------------------------------------+
echo  ^| STEP 18 -- Cache de TODOS os perfis de navegador    ^|
echo  +------------------------------------------------------+
echo.
echo  O QUE FAZ:
echo    O Step 9 so limpa o perfil "Default". Este passo varre
echo    TODOS os perfis (Profile 1, Profile 2, trabalho, etc).
echo.
echo  RISCO (pior cenario): BAIXO.
echo    - So o cache. Favoritos, senhas, historico, sessoes,
echo      cookies e logins NAO sao tocados.
echo.
echo  DICA: feche os navegadores antes (arquivos em uso sao
echo  simplesmente pulados, sem erro).
echo.
set /p ans18="  >> Limpar cache de todos os perfis? (Y/N): "
if /i "!ans18!"=="Y" (
    for %%B in (
        "%LocalAppData%\Google\Chrome\User Data"
        "%LocalAppData%\Microsoft\Edge\User Data"
        "%LocalAppData%\BraveSoftware\Brave-Browser\User Data"
    ) do (
        if exist %%B (
            for /d %%P in ("%%~B\*") do (
                rd /s /q "%%P\Cache" 2>nul
                rd /s /q "%%P\Code Cache" 2>nul
                rd /s /q "%%P\GPUCache" 2>nul
                rd /s /q "%%P\Service Worker\CacheStorage" 2>nul
            )
        )
    )
    echo   [OK] Cache de todos os perfis limpo.
) else (
    echo   [SKIP]
)


:: ============================================================
:: STEP 19 -- VS Code / Cursor caches (SEGURO)
:: ============================================================
echo.
echo  +------------------------------------------------------+
echo  ^| STEP 19 -- Caches do VS Code / Cursor               ^|
echo  +------------------------------------------------------+
echo.
echo  O QUE FAZ:
echo    Remove caches de UI, GPU e dados de versoes antigas.
echo    CachedData de versoes antigas pode somar varios GB.
echo.
echo  RISCO (pior cenario): BAIXO.
echo    - NAO remove extensoes, configuracoes, nem seus arquivos.
echo    - So caches regeneraveis. Feche o editor antes.
echo.
set /p ans19="  >> Limpar caches do VS Code / Cursor? (Y/N): "
if /i "!ans19!"=="Y" (
    for %%E in (
        "%AppData%\Code"
        "%AppData%\Cursor"
    ) do (
        if exist %%E (
            rd /s /q "%%~E\Cache" 2>nul
            rd /s /q "%%~E\CachedData" 2>nul
            rd /s /q "%%~E\GPUCache" 2>nul
            rd /s /q "%%~E\Code Cache" 2>nul
            rd /s /q "%%~E\logs" 2>nul
        )
    )
    echo   [OK] Caches do editor limpos.
) else (
    echo   [SKIP]
)


:: ============================================================
:: STEP 20 -- Caches de ferramentas dev no perfil (SEGURO)
:: ============================================================
echo.
echo  +------------------------------------------------------+
echo  ^| STEP 20 -- Caches de build/dev do usuario           ^|
echo  +------------------------------------------------------+
echo.
echo  O QUE FAZ:
echo    Limpa caches de download/compilacao que ficam no seu
echo    perfil: yarn, go-build, gradle. Redownload rapido depois.
echo.
echo  RISCO (pior cenario): BAIXO.
echo    - Primeira build/instalacao seguinte fica mais lenta.
echo    - NAO remove pacotes de projetos nem codigo-fonte.
echo.
echo  OBS: .nuget e node_modules NAO sao tocados de proposito
echo  (podem estar em uso ativo por projetos).
echo.
set /p ans20="  >> Limpar yarn/go-build/gradle caches? (Y/N): "
if /i "!ans20!"=="Y" (
    if exist "%LocalAppData%\Yarn\Cache"        rd /s /q "%LocalAppData%\Yarn\Cache" 2>nul
    if exist "%LocalAppData%\go-build"          rd /s /q "%LocalAppData%\go-build" 2>nul
    if exist "%USERPROFILE%\.gradle\caches"     rd /s /q "%USERPROFILE%\.gradle\caches" 2>nul
    echo   [OK] Caches de dev limpos.
) else (
    echo   [SKIP]
)


:: ============================================================
:: STEP 21 -- VS Code Server (WSL) + cache do perfil (SEGURO)
:: ============================================================
echo.
echo  +------------------------------------------------------+
echo  ^| STEP 21 -- VS Code Server de WSL antigos + .cache   ^|
echo  +------------------------------------------------------+
echo.
echo  O QUE FAZ:
echo    Remove o cache do VS Code Server (vscode-remote-wsl),
echo    que sobra de conexoes a distros WSL - inclusive as que
echo    voce vai aposentar. O VS Code reinstala sozinho quando
echo    voce reconectar. Tambem esvazia %USERPROFILE%\.cache.
echo.
echo  RISCO (pior cenario): BAIXO.
echo    - Primeira reconexao a uma distro WSL fica mais lenta
echo      (reinstala o server). Nada de codigo ou config perdido.
echo.
set /p ans21="  >> Limpar VS Code Server (WSL) e .cache? (Y/N): "
if /i "!ans21!"=="Y" (
    if exist "%USERPROFILE%\vscode-remote-wsl" (
        rd /s /q "%USERPROFILE%\vscode-remote-wsl" 2>nul
        echo   [OK] vscode-remote-wsl limpo.
    ) else (
        echo   [--] vscode-remote-wsl nao encontrado.
    )
    if exist "%USERPROFILE%\.cache" (
        del /f /s /q "%USERPROFILE%\.cache\*" 2>nul
        echo   [OK] .cache esvaziado.
    ) else (
        echo   [--] .cache nao encontrado.
    )
) else (
    echo   [SKIP]
)


:: ============================================================
::  ALL DONE
:: ============================================================
echo.
echo  +------------------------------------------------------+
echo  ^|   All selected steps completed!                     ^|
echo  ^|   Your PC is now cleaner. Run this once a month     ^|
echo  ^|   to keep things tidy.                              ^|
echo  +------------------------------------------------------+
echo.
pause
endlocal