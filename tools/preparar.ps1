# Trae el proyecto del juego y lo que necesita para compilarse, en las versiones con las que está probado, y le aplica el parche.
# Se puede repetir: lo que ya está se queda como está. No baja nada de Konami.
. (Join-Path $PSScriptRoot 'comun.ps1')
if (-not (Get-Command git -EA SilentlyContinue)) { throw 'Falta Git: https://git-scm.com/downloads/win' }
$null = Find-Python; $null = Find-VisualStudio          # hacen falta después: que lo digan ya, si no están
$env:GIT_TERMINAL_PROMPT = '0'             # si una dirección ya no existe, que falle en vez de pedir una contraseña
$descargas = Join-Path $raiz 'descargas'

# Un repositorio en un commit concreto, sin su historia y con sus finales de línea tal como los publica: los parches los necesitan.
function Get-Arbol([string]$destino, [string]$url, [string]$commit) {
    & git init -q $destino
    & git -C $destino config core.autocrlf input
    & git -C $destino fetch -q --depth 1 $url $commit
    if ($LASTEXITCODE -eq 0) { & git -C $destino -c advice.detachedHead=false checkout -q FETCH_HEAD }
}

# --- el proyecto del juego, y dentro el motor ------------------------------------------------------------------------
if (Test-Path -LiteralPath "$arbol\Program.cs") { Write-Host '== el juego ya estaba' -ForegroundColor Cyan } else {
    Invoke-Paso 'preparar-1-juego' { Get-Arbol $arbol 'https://github.com/Spicywonda/castlevania-chronicles-recomp' 'fb330c72d38e25c7e7ad7db57213bf0bce85067c' }
}
if (Test-Path -LiteralPath "$motor\RecompOne.sln") { Write-Host '== RecompOne ya estaba' -ForegroundColor Cyan } else {
    Invoke-Paso 'preparar-2-recompone' { Get-Arbol $motor 'https://github.com/BlackLabelHQ/RecompOne' 'd81dec8c9622fdcd0865d73588a3baa8d3c3a605' }
}
# Primero los parches del propio juego, en su orden, y encima el nuestro.
if (Select-String -LiteralPath "$motor\RecompOne.Runtime\RecompOne.Runtime.csproj" -Pattern 'RECOMPONE_UWP' -SimpleMatch -Quiet) {
    Write-Host '== los parches ya estaban puestos' -ForegroundColor Cyan
} else {
    $parches = @(Get-ChildItem -LiteralPath "$arbol\patches\runtime" -Filter *.patch | Sort-Object Name | ForEach-Object FullName) +
        (Join-Path $repo 'patches\01-recompone-uwp.patch')
    Invoke-Paso 'preparar-3-parches' {
        foreach ($p in $parches) {
            "aplicando $(Split-Path -Leaf $p)"
            & git -C $motor apply --whitespace=nowarn $p
            if ($LASTEXITCODE) { return }
        }
    }
}

# --- las bibliotecas de la consola -----------------------------------------------------------------------------------
if (Test-Path -LiteralPath "$dep\x64\bin\SDL2.dll") { Write-Host '== SDL2 y Mesa ya estaban' -ForegroundColor Cyan } else {
    Invoke-Paso 'preparar-4-sdl2-y-mesa' { Get-Arbol $dep 'https://github.com/worleydl/uwp-dep' '0ec87d2406b47743772e2787654275a6f6c0e284' }
}
if (Test-Path -LiteralPath "$cimgui\imgui\imgui.cpp") { Write-Host '== cimgui ya estaba' -ForegroundColor Cyan } else {
    Invoke-Paso 'preparar-5-cimgui' {
        Get-Arbol $cimgui 'https://github.com/cimgui/cimgui' '7c16d31cdb9d2db3038b324fe967ffa76b02c8c4'
        if (-not $LASTEXITCODE) { Get-Arbol "$cimgui\imgui" 'https://github.com/ocornut/imgui' '6d948ab47ecf984239af01434f3ed03808dbf188' }
    }
}

# --- con qué se compila ----------------------------------------------------------------------------------------------
# El SDK de .NET, comprobado por el SHA-512 que publica Microsoft. Se queda en esta carpeta: no se instala en Windows.
if (Test-Path -LiteralPath "$sdk\dotnet.exe") { Write-Host '== .NET ya estaba' -ForegroundColor Cyan } else {
    $zip = "$descargas\dotnet-sdk-10.0.401-win-x64.zip"
    Invoke-Paso 'preparar-6-dotnet' {
        New-Item -ItemType Directory -Force "$descargas\dotnet" | Out-Null
        if (-not (Test-Path -LiteralPath $zip)) {
            & curl.exe --fail -sSL -o "$zip.parte" 'https://builds.dotnet.microsoft.com/dotnet/Sdk/10.0.401/dotnet-sdk-10.0.401-win-x64.zip'
            if ($LASTEXITCODE) { return }
            Move-Item -LiteralPath "$zip.parte" $zip -Force
        }
        $es = (Get-FileHash -LiteralPath $zip -Algorithm SHA512).Hash
        if ($es -ne '24B670AD3D923BFCF47DF6C3B034152398B42F6DBC388E10D783AEE1CFB5E5817D399FC0AE2A12CFA822A55E61D34830CCB15C50EF6EFEE437AB874BB7C79430') {
            "error: $zip no es el archivo que se esperaba: apártalo y repite."; $global:LASTEXITCODE = 1; return
        }
        & "$env:SystemRoot\System32\tar.exe" -xf $zip -C "$descargas\dotnet"
    }
    Move-Item -LiteralPath "$descargas\dotnet" $sdk
}
# Y las bibliotecas de .NET que usan el juego y el motor. Van en la carpeta «nuget», cada una en su versión.
Copy-Anfitrion
Invoke-Paso 'preparar-7-nuget' {
    & "$sdk\dotnet.exe" restore "$motor\RecompOne.Recompiler\RecompOne.Recompiler.csproj"
    if (-not $LASTEXITCODE) { & "$sdk\dotnet.exe" restore "$arbol\xbox\CastlevaniaChronicles.Xbox.csproj" -p:XboxUwp=true }
}
Write-Host "todo listo en $raiz. La carpeta «descargas» ya no hace falta." -ForegroundColor Green
