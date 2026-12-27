# Saca de tu disco el código del juego y lo compila para la consola: game\salida\CastlevaniaChronicles.exe
#   compilar.ps1 -Disco 'D:\discos\Castlevania Chronicles (USA).cue'
# Deja además el disco en partes, como lo acepta la consola: paquetes\disco\
# Se puede repetir las veces que haga falta. Tu disco no se toca.
param([Parameter(Mandatory)][string]$Disco)
. (Join-Path $PSScriptRoot 'comun.ps1')
Confirm-Ruta $Disco 'Es la ruta que has puesto en -Disco.'
Confirm-Ruta "$sdk\dotnet.exe" 'Falta .NET: ejecuta preparar.ps1.'
Confirm-Ruta "$arbol\xbox\CastlevaniaChronicles.Xbox.csproj" 'Falta el proyecto del juego: ejecuta preparar.ps1.'
$python = Find-Python
$null = Find-VisualStudio
$Disco = (Resolve-Path -LiteralPath $Disco).ProviderPath
Copy-Anfitrion

# --- tu disco --------------------------------------------------------------------------------------------------------
Invoke-Paso 'compilar-1-disco' { & $python -X utf8 (Join-Path $PSScriptRoot 'disco.py') $Disco "$paquetes\disco" }

# --- el código del juego ---------------------------------------------------------------------------------------------
# RecompOne lo traduce del código de la PlayStation a C#. Es la configuración del proyecto, con tu disco en vez del suyo.
$config = [IO.File]::ReadAllText("$arbol\config\CastlevaniaChronicles.json")
$mia = [regex]::Replace($config, '("cue"\s*:\s*)"[^"]*"', { param($m) $m.Groups[1].Value + '"' + ($Disco -replace '\\', '/') + '"' })
if ($mia -eq $config) { throw "No encuentro dónde se pone el disco en $arbol\config\CastlevaniaChronicles.json" }
[IO.File]::WriteAllText("$arbol\config\xbox.json", $mia, (New-Object Text.UTF8Encoding $false))
Invoke-Paso 'compilar-2-recompilador' { & "$sdk\dotnet.exe" build "$motor\RecompOne.Recompiler" -c Release }
Invoke-Paso 'compilar-3-codigo' {
    Push-Location "$arbol\config"
    & "$sdk\dotnet.exe" "$motor\RecompOne.Recompiler\bin\Release\net10.0\recompone.dll" xbox.json
    Pop-Location
    # Los retoques que el proyecto le hace a ese código antes de compilarlo: en el PC los pide su propia compilación, y aquí no.
    foreach ($guion in 'patch-sprite-visibility', 'patch-contact-invincibility', 'patch-sound-bank-wait', 'patch-extras') {
        if ($LASTEXITCODE) { return }
        & $python -X utf8 "$arbol\scripts\$guion.py"
    }
}

# --- el juego --------------------------------------------------------------------------------------------------------
# NativeAOT busca el enlazador de Visual Studio con vswhere, que no suele estar en el PATH.
$env:PATH = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer;$env:PATH"
Invoke-Paso 'compilar-4-juego' {
    & "$sdk\dotnet.exe" publish "$arbol\xbox\CastlevaniaChronicles.Xbox.csproj" -c Release -p:XboxUwp=true -o "$arbol\salida"
}

# --- cimgui ----------------------------------------------------------------------------------------------------------
# Dibuja los avisos y el contador de fotogramas. La que trae ImGui.NET es de escritorio: usa el portapapeles y el teclado de Windows.
Import-VisualStudio
New-Item -ItemType Directory -Force "$cimgui\build" | Out-Null
Invoke-Paso 'compilar-5-cimgui' {
    Push-Location "$cimgui\build"
    & cl.exe /nologo /MP /LD /MD /O2 /GR /EHsc /std:c++14 /DNDEBUG /DWINAPI_FAMILY=WINAPI_FAMILY_APP /DIMGUI_DISABLE_WIN32_FUNCTIONS `
        /DIMGUI_DISABLE_OBSOLETE_FUNCTIONS=1 "/I$cimgui" "/I$cimgui\imgui" "$cimgui\cimgui.cpp" "$cimgui\imgui\imgui.cpp" `
        "$cimgui\imgui\imgui_draw.cpp" "$cimgui\imgui\imgui_demo.cpp" "$cimgui\imgui\imgui_widgets.cpp" "$cimgui\imgui\imgui_tables.cpp" `
        /Fe:cimgui.dll /link /APPCONTAINER WindowsApp.lib
    Pop-Location
}
$exe = Join-Path $arbol 'salida\CastlevaniaChronicles.exe'
Confirm-Ruta $exe 'La compilación no ha dejado el programa.'
Write-Host ('listo: {0}  ({1:N1} MB)' -f $exe, ((Get-Item -LiteralPath $exe).Length / 1MB)) -ForegroundColor Green
Write-Host "       y tu disco, en partes: $paquetes\disco" -ForegroundColor Green
