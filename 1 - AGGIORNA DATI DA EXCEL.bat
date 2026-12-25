@echo off
chcp 65001 > nul
title SOMBRA RESORT S.a r.l. - Aggiornamento Dati da Excel
color 0B
cd /d "%~dp0"

set "NO_PUSH=0"
set "NO_PAUSE=0"
for %%A in (%*) do (
    if /I "%%~A"=="--no-push" set "NO_PUSH=1"
    if /I "%%~A"=="--no-pause" set "NO_PAUSE=1"
)

echo ======================================================================
echo   SOMBRA RESORT S.a r.l. - AGGIORNAMENTO DATI MENSILI DA EXCEL
echo   File letti:
echo   - uploads\CONTA Sombra Resort Sàrl.xlsx (Olky Pay e Revolut)
echo   - uploads\Partecipazione\Sombra Resort conta Banco Brasil.xlsx
echo ======================================================================
echo.

echo [1/3] Verifica Python e rigenerazione data.js...
python --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [ERRORE] Python non trovato nel sistema.
    echo Installa Python oppure verifica che sia aggiunto al PATH.
    if "%NO_PAUSE%"=="0" pause
    exit /b 1
)

python "%~dp0build_data_js.py"
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo [ERRORE] Impossibile rigenerare data.js dai file Excel.
    echo Verifica che i file Excel non siano aperti/bloccati e che openpyxl sia installato.
    if "%NO_PAUSE%"=="0" pause
    exit /b 1
)

echo.
echo [2/3] Aggiornamento catalogo Media (se presente)...
if exist "%~dp0update_media_data.ps1" (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0update_media_data.ps1" -RootDir "%~dp0" >nul 2>&1
    echo   Catalogo media verificato.
) else (
    echo   Nessuno script media da eseguire.
)

echo.
echo [3/3] Sincronizzazione con GitHub (versione WEB)...
if "%NO_PUSH%"=="1" (
    echo   Modalita solo locale [--no-push]: salto la pubblicazione su GitHub.
    goto :DONE
)

choice /C SN /N /M "Vuoi pubblicare subito l'aggiornamento anche sulla versione WEB (GitHub)? [S=Si / N=No]: "
if errorlevel 2 goto :SKIP_PUSH

echo.
echo   Salvataggio e invio su GitHub in corso...
git add "uploads/CONTA Sombra Resort Sàrl.xlsx" "uploads/Partecipazione/Sombra Resort conta Banco Brasil.xlsx" data.js index.html partecipazioni.html bilancio_brasil.html dre_brasil.html contabilita.html banca.html ammortamenti.html aml.html documenti.html
git commit -m "Aggiornamento dati mensili da Excel [skip ci]"
if errorlevel 1 (
    echo   Nessuna nuova modifica dati da committare su Git.
) else (
    git push
    if errorlevel 1 (
        echo   [ATTENZIONE] I dati locali PC sono aggiornati, ma il push su GitHub non e' riuscito.
        echo   Verifica la connessione Internet oppure pubblica tramite GitHub Desktop.
    ) else (
        echo   Pubblicazione su GitHub completata con successo!
    )
)
goto :DONE

:SKIP_PUSH
echo.
echo   I dati della versione PC sono stati aggiornati correttamente.
echo   Per aggiornare anche la versione WEB puoi usare GitHub Desktop o rilanciare questo script.

:DONE
echo.
echo ======================================================================
echo   FATTO! Ricarica la pagina dell'app con F5 per vedere i nuovi dati.
echo ======================================================================
echo.
if "%NO_PAUSE%"=="0" pause
exit /b 0
