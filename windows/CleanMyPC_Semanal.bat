@echo off
setlocal EnableDelayedExpansion
color 0A
title CleanMyPC - Limpeza Semanal (Sem Admin)

rem ================================================================
rem  CleanMyPC_Semanal.bat
rem  Limpeza de rotina: cache de usuario, navegadores, temp, thumbs
rem  NAO precisa ser executado como Administrador
rem
rem  REGRA DE SEGURANCA: este script SO usa variaveis de ambiente
rem  (%TEMP%, %LocalAppData%, %AppData%) e caminhos fixos em C:\.
rem  O drive D: NUNCA e referenciado em nenhum comando abaixo.
rem ================================================================

rem --- Trava de seguranca: aborta se o Windows nao estiver em C: ---
if /i not "%SystemDrive%"=="C:" (
    echo.
    echo  [ABORTADO] O Windows desta maquina nao esta instalado em C:.
    echo  Por seguranca, nenhum comando foi executado.
    echo.
    pause
    exit /b 1
)

cls
echo.
echo  +--------------------------------------------------------+
echo  ^|       CleanMyPC - Limpeza Semanal (Sem Admin)          ^|
echo  ^|   Cache de usuario, navegadores, temp e thumbnails     ^|
echo  ^|     Escopo: SOMENTE C:  -  D: nunca e tocado           ^|
echo  +--------------------------------------------------------+
echo.
echo  Pressione qualquer tecla para iniciar a limpeza automatica...
pause >nul

rem --- Mede espaco livre em C: ANTES da limpeza (em MB) ---
set FREE_BEFORE=0
for /f "delims=" %%A in ('powershell -NoProfile -Command "[math]::Round((Get-PSDrive C).Free/1MB)" 2^>nul') do set FREE_BEFORE=%%A

echo.
echo  ============================================================
echo   [1/8] TEMP DO USUARIO  (%%TEMP%%)
echo  ============================================================
rem Arquivos de instaladores, apps e scripts que nunca foram limpos.
rem Arquivos travados/em uso sao ignorados automaticamente (2^>nul),
rem entao o loop nunca trava esperando um arquivo aberto.
del /f /q /s "%TEMP%\*" >nul 2>&1
for /d %%D in ("%TEMP%\*") do rd /s /q "%%D" >nul 2>&1
echo   [OK] Temp do usuario limpo.

echo.
echo  ============================================================
echo   [2/8] CACHE DE NAVEGADORES (Chrome / Edge / Firefox)
echo  ============================================================
rem Remove apenas pastas de cache de assets web (Cache, Code Cache,
rem GPUCache). Senhas, favoritos, historico e cookies NAO sao
rem afetados - so o cache temporario de paginas.
for %%D in (
    "%LocalAppData%\Google\Chrome\User Data\Default\Cache"
    "%LocalAppData%\Google\Chrome\User Data\Default\Code Cache"
    "%LocalAppData%\Google\Chrome\User Data\Default\GPUCache"
    "%LocalAppData%\Microsoft\Edge\User Data\Default\Cache"
    "%LocalAppData%\Microsoft\Edge\User Data\Default\Code Cache"
    "%LocalAppData%\Microsoft\Edge\User Data\Default\GPUCache"
) do (
    if exist "%%~D" rd /s /q "%%~D" >nul 2>&1
)
if exist "%AppData%\Mozilla\Firefox\Profiles" (
    for /d %%P in ("%AppData%\Mozilla\Firefox\Profiles\*") do (
        if exist "%%P\cache2" rd /s /q "%%P\cache2" >nul 2>&1
    )
)
echo   [OK] Caches de navegadores limpos.

echo.
echo  ============================================================
echo   [3/8] THUMBNAILS E ICONES DO EXPLORER
echo  ============================================================
rem Banco de miniaturas/icones do Explorer - recriado sozinho pelo
rem Windows na proxima vez que voce abrir uma pasta.
del /f /q /s "%LocalAppData%\Microsoft\Windows\Explorer\thumbcache_*.db" >nul 2>&1
del /f /q /s "%LocalAppData%\Microsoft\Windows\Explorer\iconcache_*.db" >nul 2>&1
echo   [OK] Cache de thumbnails/icones limpo.

echo.
echo  ============================================================
echo   [4/8] RELATORIOS DE ERRO (WER) E DUMPS DE MEMORIA DO USUARIO
echo  ============================================================
rem Relatorios de crash e minidumps gerados por aplicativos do
rem usuario (nao confundir com dumps de kernel, esses ficam no
rem script Admin pois exigem privilegios elevados).
if exist "%LocalAppData%\Microsoft\Windows\WER\ReportArchive" rd /s /q "%LocalAppData%\Microsoft\Windows\WER\ReportArchive" >nul 2>&1
if exist "%LocalAppData%\Microsoft\Windows\WER\ReportQueue" rd /s /q "%LocalAppData%\Microsoft\Windows\WER\ReportQueue" >nul 2>&1
if exist "%LocalAppData%\CrashDumps" del /f /q /s "%LocalAppData%\CrashDumps\*" >nul 2>&1
echo   [OK] WER e dumps de usuario limpos.

echo.
echo  ============================================================
echo   [5/8] LOGS (.log) ANTIGOS  (mais de 7 dias)
echo  ============================================================
rem Apaga somente arquivos .log com mais de 7 dias dentro de Temp
rem e AppData. O forfiles ignora silenciosamente o que nao existe,
rem entao nao ha risco de travar o script.
if exist "%TEMP%" forfiles /p "%TEMP%" /s /m *.log /d -7 /c "cmd /c del /f /q @path" >nul 2>&1
if exist "%LocalAppData%" forfiles /p "%LocalAppData%" /s /m *.log /d -7 /c "cmd /c del /f /q @path" >nul 2>&1
echo   [OK] Logs antigos removidos.

echo.
echo  ============================================================
echo   [6/8] RESIDUOS DE ATUALIZADORES ELECTRON (Teams, Discord, etc)
echo  ============================================================
rem Pastas temporarias de auto-update de apps Electron/Squirrel
rem (VSCode, Discord, Obsidian, Teams, Opera...). Costumam acumular
rem centenas de MB a varios GB sem o usuario perceber.
for %%D in (
    "%LocalAppData%\SquirrelTemp"
    "%LocalAppData%\desktop-updater"
    "%LocalAppData%\obsidian-updater"
    "%LocalAppData%\Packages\MSTeams_8wekyb3d8bbwe\LocalCache"
    "%LocalAppData%\Packages\MSTeams_8wekyb3d8bbwe\TempState"
) do (
    if exist "%%~D" rd /s /q "%%~D" >nul 2>&1
)
echo   [OK] Residuos de atualizadores limpos.

echo.
echo  ============================================================
echo   [7/8] CACHE DE SHADER (GPU) - NVIDIA / DirectX
echo  ============================================================
rem Cache de shaders compilados - reconstruido automaticamente pelos
rem jogos/apps na primeira execucao apos a limpeza.
for %%D in (
    "%LocalAppData%\NVIDIA\DXCache"
    "%LocalAppData%\NVIDIA\GLCache"
    "%LocalAppData%\NVIDIA Corporation\NV_Cache"
    "%LocalAppData%\D3DSCache"
) do (
    if exist "%%~D" rd /s /q "%%~D" >nul 2>&1
)
echo   [OK] Cache de shader/GPU limpo.

echo.
echo  ============================================================
echo   [8/8] DNS E LIXEIRA (somente C:)
echo  ============================================================
rem -DriveLetter C garante que SOMENTE a lixeira do drive C: seja
rem esvaziada. Sem esse parametro, o comando esvaziaria a lixeira
rem de TODOS os drives, incluindo o D: - por isso ele e obrigatorio aqui.
ipconfig /flushdns >nul 2>&1
powershell -NoProfile -Command "Clear-RecycleBin -DriveLetter C -Force -ErrorAction SilentlyContinue" >nul 2>&1
echo   [OK] DNS resetado e Lixeira do C: esvaziada (D: intocado).

rem --- Mede espaco livre em C: DEPOIS da limpeza (em MB) ---
set FREE_AFTER=0
for /f "delims=" %%A in ('powershell -NoProfile -Command "[math]::Round((Get-PSDrive C).Free/1MB)" 2^>nul') do set FREE_AFTER=%%A
set /a FREED=FREE_AFTER-FREE_BEFORE

echo.
echo  +--------------------------------------------------------+
echo  ^|               LIMPEZA CONCLUIDA                        ^|
echo  +--------------------------------------------------------+
echo   Espaco livre antes : %FREE_BEFORE% MB
echo   Espaco livre depois: %FREE_AFTER% MB
echo   Espaco recuperado  : %FREED% MB (aproximado)
echo   O drive D: nao foi tocado em nenhum momento.
echo.
echo  Dica: agende esta tarefa no Agendador de Tarefas do Windows
echo  para rodar 1x por semana automaticamente.
echo.
pause
endlocal
