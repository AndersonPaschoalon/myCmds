@echo off

:: ============================================================
:: STEP 0 -- DIAGNOSTICO (somente leitura, nao apaga nada)
:: ============================================================
echo.
echo  +------------------------------------------------------+
echo  ^| STEP 0 -- Diagnostico: o que ocupa o C:             ^|
echo  +------------------------------------------------------+
echo.
echo  O QUE FAZ:
echo    Apenas LE e lista os maiores devoradores de espaco.
echo    NAO apaga absolutamente nada. Use para decidir onde
echo    concentrar a limpeza.
echo.
set /p ans0="  >> Rodar diagnostico do C:? (Y/N): "
if /i "!ans0!"=="Y" (

    echo.
    echo   === Espaco livre no C: ===
    for /f "tokens=1-3" %%a in ('wmic logicaldisk where "DeviceID='C:'" get FreeSpace^,Size /value ^| find "="') do set "%%a"
    echo   (veja abaixo o detalhamento)

    echo.
    echo   === Arquivos unicos gigantes na raiz do C: ===
    dir C:\ /a:-d /o:-s 2>nul | findstr /i "hiberfil pagefile swapfile"

    echo.
    echo   === Top 15 maiores pastas no seu perfil de usuario ===
    PowerShell -NoProfile -ExecutionPolicy Bypass -Command ^
    "Get-ChildItem -Path $env:USERPROFILE -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object { $s=(Get-ChildItem $_.FullName -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum; [PSCustomObject]@{GB=[math]::Round($s/1GB,2); Pasta=$_.FullName} } | Sort-Object GB -Descending | Select-Object -First 15 | Format-Table -AutoSize"

    echo.
    echo   === Top 15 maiores pastas em C:\ (nivel 1) ===
    PowerShell -NoProfile -ExecutionPolicy Bypass -Command ^
    "Get-ChildItem -Path C:\ -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object { $s=(Get-ChildItem $_.FullName -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum; [PSCustomObject]@{GB=[math]::Round($s/1GB,2); Pasta=$_.FullName} } | Sort-Object GB -Descending | Select-Object -First 15 | Format-Table -AutoSize"

    echo   [OK] Diagnostico concluido. Anote os maiores e mire neles.
) else (
    echo   [SKIP]
)