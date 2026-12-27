# Lo que comparten los demás guiones: las rutas, Visual Studio y cómo se cuenta cada paso. No se ejecuta solo.
#
# Todo va en una misma carpeta, la que contiene a este repositorio:
#
#   <raíz>\castlevania-chronicles-xbox\  este repositorio
#   <raíz>\game\                         el proyecto del juego, con RecompOne dentro y los parches    \
#   <raíz>\dotnet\                       el SDK de .NET, que lo compila                                |
#   <raíz>\nuget\                        las bibliotecas de .NET que usan el juego y el motor          |  los trae
#   <raíz>\cimgui\                       el código de cimgui, que dibuja los avisos                    |  preparar.ps1
#   <raíz>\uwp-dep\                      SDL2 y Mesa, ya compiladas para la consola                   /
#   <raíz>\paquetes\                     lo que va a la consola: el paquete, y tu disco en partes
#   <raíz>\registros\                    todo lo que dice cada paso
$ErrorActionPreference = 'Stop'
(Get-Process -Id $PID).PriorityClass = 'BelowNormal'       # compila con todos los núcleos sin estorbar a lo demás

$repo      = Split-Path -Parent $PSScriptRoot
$raiz      = Split-Path -Parent $repo
$arbol     = Join-Path $raiz 'game'
$motor     = Join-Path $arbol 'vendor\RecompOne'
$sdk       = Join-Path $raiz 'dotnet'
$cimgui    = Join-Path $raiz 'cimgui'
$dep       = Join-Path $raiz 'uwp-dep'
$paquetes  = Join-Path $raiz 'paquetes'
$registros = Join-Path $raiz 'registros'

# .NET, sin tocar tu perfil ni tu PATH, y sin procesos que se queden abiertos al acabar.
$env:DOTNET_ROOT = $sdk
$env:DOTNET_CLI_HOME = Join-Path $raiz 'nuget'
$env:NUGET_PACKAGES = Join-Path $raiz 'nuget'
$env:NUGET_HTTP_CACHE_PATH = Join-Path $raiz 'descargas\nuget'
$env:DOTNET_ADD_GLOBAL_TOOLS_TO_PATH = '0'
$env:DOTNET_GENERATE_ASPNET_CERTIFICATE = '0'
$env:DOTNET_CLI_TELEMETRY_OPTOUT = '1'
$env:DOTNET_CLI_UI_LANGUAGE = 'en'
$env:DOTNET_NOLOGO = '1'
$env:MSBUILDDISABLENODEREUSE = '1'
$env:UseSharedCompilation = 'false'

function Confirm-Ruta([string]$ruta, [string]$que) {
    if (-not (Test-Path -LiteralPath $ruta)) { throw "No está $ruta`n   $que" }
}

# La carpeta de Visual Studio 2022, si tiene las dos piezas que hacen falta. Si no, dice cuál falta.
function Find-VisualStudio {
    $vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
    Confirm-Ruta $vswhere 'Falta Visual Studio 2022.'
    $piezas = [ordered]@{
        'Microsoft.VisualStudio.Component.VC.Tools.x86.x64' = 'Desktop development with C++'
        'Microsoft.VisualStudio.ComponentGroup.UWP.Support' = 'Universal Windows Platform tools'
    }
    $vs = & $vswhere -latest -products '*' -version '[17.0,18.0)' -requires @($piezas.Keys) -property installationPath
    if (-not $vs) {
        $faltan = @($piezas.Keys | Where-Object { -not (& $vswhere -products '*' -version '[17.0,18.0)' -requires $_ -property installationPath) })
        throw 'A Visual Studio 2022 le falta: ' + (@($faltan | ForEach-Object { "«$($piezas[$_])»" }) -join ', ') + '. Se añade con su instalador.'
    }
    return $vs
}

# Trae a esta sesión el entorno «store» de Visual Studio: las cabeceras y las bibliotecas que la consola admite.
function Import-VisualStudio {
    $bat = Join-Path (Find-VisualStudio) 'VC\Auxiliary\Build\vcvarsall.bat'
    & cmd.exe /c "`"$bat`" x64 store >nul 2>&1 && set" | ForEach-Object {
        if ($_ -match '^([^=]+)=(.*)$') { Set-Item -Path "Env:$($Matches[1])" -Value $Matches[2] -EA SilentlyContinue }
    }
    if ($env:VSCMD_ARG_app_plat -ne 'UWP') { throw 'vcvarsall.bat x64 store no ha dejado su entorno.' }
}

# Python 3, sea por su lanzador («py») o por su nombre. El «python» de un Windows sin Python solo abre la Tienda: ese no vale.
function Find-Python {
    $ErrorActionPreference = 'SilentlyContinue'
    foreach ($orden in @('py', '-3'), @('python'), @('python3')) {
        if (-not (Get-Command $orden[0])) { continue }
        $opciones = @($orden | Select-Object -Skip 1)
        $ruta = & $orden[0] @opciones -c 'import sys; print(sys.executable if sys.version_info >= (3, 8) else 0)' 2>$null
        if ($ruta -and (Test-Path -LiteralPath $ruta)) { return $ruta }
    }
    throw 'Falta Python 3.8 o más nuevo: https://www.python.org/downloads/windows/'
}

# Pone nuestra entrada para la consola dentro del proyecto del juego.
function Copy-Anfitrion {
    New-Item -ItemType Directory -Force "$arbol\xbox" | Out-Null
    Copy-Item -LiteralPath "$repo\src\CastlevaniaChronicles.Xbox.csproj", "$repo\src\XboxProgram.cs" -Destination "$arbol\xbox" -Force
    Copy-Item -LiteralPath "$repo\src\Directory.Build.props" -Destination $arbol -Force
}

# Ejecuta un paso guardando todo lo que dice en registros\<nombre>.log. Si falla, enseña lo que importa y se detiene.
# Sus variables empiezan todas por «paso»: la orden que recibe ve las de esta función antes que las de su propio guion.
function Invoke-Paso([string]$pasoNombre, [scriptblock]$pasoOrden) {
    New-Item -ItemType Directory -Force $registros | Out-Null
    $pasoRegistro = Join-Path $registros "$pasoNombre.log"
    Write-Host "== $pasoNombre" -ForegroundColor Cyan
    $pasoReloj = [Diagnostics.Stopwatch]::StartNew()
    $pasoAntes = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'     # para la PowerShell de Windows, un simple aviso por stderr es un error
    $global:LASTEXITCODE = 0
    $pasoSalida = New-Object IO.StreamWriter($pasoRegistro, $false, (New-Object Text.UTF8Encoding $false))
    try {
        & $pasoOrden *>&1 | ForEach-Object { $pasoSalida.WriteLine("$_") }
        $pasoCodigo = $LASTEXITCODE
    } finally { $pasoSalida.Close(); $ErrorActionPreference = $pasoAntes }
    if ($pasoCodigo) {
        $pasoMalas = @(Select-String -LiteralPath $pasoRegistro -Pattern '\berror\b|fatal:|Unhandled exception' | Select-Object -First 8)
        if ($pasoMalas) { $pasoMalas | ForEach-Object { Write-Host "   $($_.Line)" } }
        else { Get-Content -LiteralPath $pasoRegistro -Tail 12 | ForEach-Object { Write-Host "   $_" } }
        throw "$pasoNombre ha fallado (código $pasoCodigo). Entero, en $pasoRegistro"
    }
    Write-Host ('   bien, {0:N0} s' -f $pasoReloj.Elapsed.TotalSeconds) -ForegroundColor Green
}
