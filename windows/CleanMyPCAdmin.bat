@echo off
setlocal EnableDelayedExpansion
color 0C
title CleanMyPCAdmin - Advanced System Cleanup

:: ============================================================
::  CleanMyPCAdmin.bat
::  ADVANCED cleanup / maintenance operations
::  RUN AS ADMINISTRATOR
:: ============================================================

echo.
echo  +------------------------------------------------------+
echo  ^|              CleanMyPCAdmin v0                      ^|
echo  ^|      Advanced Windows Maintenance Toolkit           ^|
echo  ^|        Run as Administrator required                ^|
echo  +------------------------------------------------------+
echo.
pause

:: ============================================================
:: STEP 1 -- DISM Component Cleanup
:: ============================================================

echo.
echo  +------------------------------------------------------+
echo  ^| STEP 1 -- WinSxS / Component Store Cleanup          ^|
echo  +------------------------------------------------------+
echo.
echo  WHAT IT DOES:
echo    Cleans old Windows component versions from WinSxS.
echo    Can recover several GB after updates accumulate.
echo.
echo  SAFE? Yes.
echo.
echo  WARNING:
echo    /ResetBase prevents uninstalling old Windows updates.
echo.
set /p ans1="  >> Run DISM cleanup? (Y/N): "

if /i "!ans1!"=="Y" (
    DISM /Online /Cleanup-Image /StartComponentCleanup /ResetBase
    echo   [OK] DISM cleanup complete.
) else (
    echo   [SKIP]
)

:: ============================================================
:: STEP 2 -- System File Checker
:: ============================================================

echo.
echo  +------------------------------------------------------+
echo  ^| STEP 2 -- System File Checker                       ^|
echo  +------------------------------------------------------+
echo.
echo  WHAT IT DOES:
echo    Verifies integrity of protected Windows files.
echo.
set /p ans2="  >> Run SFC /SCANNOW ? (Y/N): "

if /i "!ans2!"=="Y" (
    sfc /scannow
    echo   [OK] SFC completed.
) else (
    echo   [SKIP]
)

:: ============================================================
:: STEP 3 -- Windows Update Cache
:: ============================================================

echo.
echo  +------------------------------------------------------+
echo  ^| STEP 3 -- Windows Update Cache                      ^|
echo  +------------------------------------------------------+
echo.

set /p ans3="  >> Clean Windows Update cache? (Y/N): "

if /i "!ans3!"=="Y" (

    net stop wuauserv /y
    net stop bits /y

    rd /s /q "%WINDIR%\SoftwareDistribution\Download"

    mkdir "%WINDIR%\SoftwareDistribution\Download"

    net start wuauserv
    net start bits

    echo   [OK] Windows Update cache cleaned.
) else (
    echo   [SKIP]
)

:: ============================================================
:: STEP 4 -- Event Logs
:: ============================================================

echo.
echo  +------------------------------------------------------+
echo  ^| STEP 4 -- Windows Event Logs                        ^|
echo  +------------------------------------------------------+
echo.

set /p ans4="  >> Clear Windows Event Logs? (Y/N): "

if /i "!ans4!"=="Y" (

    for /F "tokens=*" %%G in ('wevtutil.exe el') do (
        wevtutil.exe cl "%%G"
    )

    echo   [OK] Event logs cleared.
) else (
    echo   [SKIP]
)

:: ============================================================
:: STEP 5 -- Driver / Shader Caches
:: ============================================================

echo.
echo  +------------------------------------------------------+
echo  ^| STEP 5 -- GPU Shader Caches                         ^|
echo  +------------------------------------------------------+
echo.

set /p ans5="  >> Clean GPU shader caches? (Y/N): "

if /i "!ans5!"=="Y" (

    for %%D in (
        "%LocalAppData%\NVIDIA\DXCache"
        "%LocalAppData%\NVIDIA\GLCache"
        "%LocalAppData%\NVIDIA Corporation\NV_Cache"
        "%LocalAppData%\D3DSCache"
    ) do (
        if exist %%D (
            rd /s /q %%D
        )
    )

    echo   [OK] Shader caches removed.
) else (
    echo   [SKIP]
)

:: ============================================================
:: STEP 6 -- Docker Build Cache
:: ============================================================

echo.
echo  +------------------------------------------------------+
echo  ^| STEP 6 -- Docker Build Cache                        ^|
echo  +------------------------------------------------------+
echo.

echo  SAFE:
echo    Removes ONLY BuildKit cache layers.
echo.
echo  DOES NOT:
echo    - remove containers
echo    - remove volumes
echo    - remove running images
echo.

set /p ans6="  >> Run docker builder prune -af ? (Y/N): "

if /i "!ans6!"=="Y" (

    docker builder prune -af

    echo   [OK] Docker build cache cleaned.
) else (
    echo   [SKIP]
)

:: ============================================================
:: STEP 7 -- WSL Shutdown Helper
:: ============================================================

echo.
echo  +------------------------------------------------------+
echo  ^| STEP 7 -- WSL Shutdown                              ^|
echo  +------------------------------------------------------+
echo.

set /p ans7="  >> Shutdown all WSL distros? (Y/N): "

if /i "!ans7!"=="Y" (

    wsl --shutdown

    echo   [OK] WSL shutdown complete.
) else (
    echo   [SKIP]
)

:: ============================================================
:: STEP 8 -- Docker Full System Prune (SEGURO-MODERADO)
:: ============================================================
echo.
echo  +------------------------------------------------------+
echo  ^| STEP 8 -- Docker System Prune                       ^|
echo  +------------------------------------------------------+
echo.
echo  O QUE FAZ:
echo    Remove imagens sem uso, redes orfas, e o build cache.
echo    Costuma liberar MUITOS GB.
echo.
echo  RISCO (pior cenario): BAIXO-MODERADO.
echo    - Imagens nao usadas por nenhum container serao apagadas
echo      e precisarao ser baixadas/reconstruidas de novo.
echo    - NAO remove volumes (seus dados de banco ficam a salvo).
echo.
echo  NAO TOCA:
echo    - Volumes nomeados (dados persistentes).
echo    - Containers em execucao.
echo.
set /p ans8="  >> Rodar docker system prune -af (sem volumes)? (Y/N): "
if /i "!ans8!"=="Y" (
    where docker >nul 2>&1
    if not errorlevel 1 (
        docker system prune -af
        echo   [OK] Docker system prune concluido.
    ) else (
        echo   [--] Docker nao encontrado.
    )
) else (
    echo   [SKIP]
)


:: ============================================================
:: STEP 9 -- Compactar o VHDX do WSL (SEGURO, requer WSL parado)
:: ============================================================
echo.
echo  +------------------------------------------------------+
echo  ^| STEP 9 -- Compactar disco virtual do WSL            ^|
echo  +------------------------------------------------------+
echo.
echo  O QUE FAZ:
echo    O WSL guarda o Linux num arquivo ext4.vhdx que CRESCE
echo    mas nunca encolhe sozinho. Este passo desliga o WSL e
echo    devolve ao Windows o espaco que foi liberado la dentro.
echo    Costuma recuperar MUITOS GB se voce ja apagou coisas no WSL.
echo.
echo  RISCO (pior cenario): BAIXO.
echo    - Nenhum dado e apagado. Apenas o arquivo e compactado.
echo    - O WSL sera DESLIGADO. Salve trabalho aberto no Linux.
echo.
echo  REQUISITOS:
echo    - Nenhum container/distro rodando durante a operacao.
echo.
set /p ans9="  >> Compactar o VHDX do WSL? (Y/N): "
if /i "!ans9!"=="Y" (
    where wsl >nul 2>&1
    if not errorlevel 1 (
        echo   Desligando WSL...
        wsl --shutdown
        timeout /t 3 >nul

        echo   Procurando arquivos ext4.vhdx do WSL...
        set "FOUND_VHDX="
        for /f "delims=" %%V in ('dir /b /s "%LocalAppData%\Packages\*ext4.vhdx" 2^>nul') do (
            set "FOUND_VHDX=1"
            echo.
            echo   Encontrado: %%V
            set /p ansC="     >> Compactar ESTE arquivo? (Y/N): "
            if /i "!ansC!"=="Y" (
                echo   Compactando via diskpart...
                (
                    echo select vdisk file="%%V"
                    echo attach vdisk readonly
                    echo compact vdisk
                    echo detach vdisk
                ) > "%TEMP%\wsl_compact.txt"
                diskpart /s "%TEMP%\wsl_compact.txt"
                del "%TEMP%\wsl_compact.txt" 2>nul
                echo   [OK] Compactado.
            ) else (
                echo   [SKIP] Este arquivo.
            )
        )
        if not defined FOUND_VHDX echo   [--] Nenhum ext4.vhdx encontrado.
    ) else (
        echo   [--] WSL nao encontrado.
    )
) else (
    echo   [SKIP]
)


:: ============================================================
:: STEP 10 -- Delivery Optimization Cache (SEGURO)
:: ============================================================
echo.
echo  +------------------------------------------------------+
echo  ^| STEP 10 -- Delivery Optimization Cache              ^|
echo  +------------------------------------------------------+
echo.
echo  O QUE FAZ:
echo    Windows guarda pedacos de updates para compartilhar na
echo    rede local. Esse cache pode chegar a varios GB.
echo.
echo  RISCO (pior cenario): BAIXO.
echo    - Windows recria conforme necessario.
echo.
set /p ans10="  >> Limpar cache de Delivery Optimization? (Y/N): "
if /i "!ans10!"=="Y" (
    net stop dosvc /y >nul 2>&1
    del /f /s /q "%WINDIR%\SoftwareDistribution\DeliveryOptimization\*" 2>nul
    net start dosvc >nul 2>&1
    echo   [OK] Delivery Optimization limpo.
) else (
    echo   [SKIP]
)


:: ============================================================
:: STEP 11 -- Windows Error Reporting / CrashDumps (SEGURO)
:: ============================================================
echo.
echo  +------------------------------------------------------+
echo  ^| STEP 11 -- Error Reports e Crash Dumps              ^|
echo  +------------------------------------------------------+
echo.
echo  O QUE FAZ:
echo    Remove relatorios de erro e dumps de travamento antigos.
echo    Dumps de memoria podem ser enormes (centenas de MB cada).
echo.
echo  RISCO (pior cenario): BAIXO.
echo    - So perde a capacidade de analisar crashes antigos.
echo.
set /p ans11="  >> Limpar relatorios de erro e crash dumps? (Y/N): "
if /i "!ans11!"=="Y" (
    del /f /s /q "%LocalAppData%\CrashDumps\*" 2>nul
    del /f /s /q "%ProgramData%\Microsoft\Windows\WER\ReportArchive\*" 2>nul
    del /f /s /q "%ProgramData%\Microsoft\Windows\WER\ReportQueue\*" 2>nul
    echo   [OK] Relatorios de erro limpos.
) else (
    echo   [SKIP]
)


echo.
echo  +------------------------------------------------------+
echo  ^|            CleanMyPCAdmin COMPLETE                  ^|
echo  +------------------------------------------------------+
echo.

pause



