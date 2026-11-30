param(
    [string]$OpenSCAD = 'C:\Program Files\OpenSCAD (Nightly)\openscad.exe'
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
if (-not ('VertuoTransparentPng' -as [type])) {
    Add-Type -Path (Join-Path $PSScriptRoot 'TransparentPng.cs') -ReferencedAssemblies System.Drawing
}
$model = (Join-Path (Split-Path $PSScriptRoot -Parent) 'Nespresso Vertuo capsule storage system.scad').Replace('\', '/')
$presets = [ordered]@{
    wall = @{ layout = 'wall'; wall_tracks = '3'; pods_per_track = '4' }
    'four-sided' = @{ layout = 'freestanding'; x_tracks = '2'; y_tracks = '1'; pods_per_track = '4' }
    'single-row' = @{ layout = 'freestanding_single_row'; x_tracks = '3'; pods_per_track = '4'; row_stand_depth = '50'; row_top_depth = '20' }
    'opposing-rows' = @{ layout = 'freestanding_opposing_rows'; x_tracks = '3'; pods_per_track = '4'; row_stand_depth = '50'; row_top_depth = '20' }
    'box-storage' = @{ layout = 'freestanding'; x_tracks = '1'; y_tracks = '1'; pods_per_track = '5'; freestanding_box_width = '160'; freestanding_box_length = '110' }
    'test-track' = @{ layout = 'test_track' }
}
$temporary = Join-Path $PSScriptRoot ('.render-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $temporary | Out-Null
try {
    foreach ($name in $presets.Keys) {
        $source = Join-Path $temporary 'view.scad'
        $scene = Get-Content -Raw -Encoding UTF8 -LiteralPath $model
        foreach ($key in $presets[$name].Keys) {
            $value = $presets[$name][$key]
            if ($key -eq 'layout') { $value = '"' + $value + '"' }
            $scene = [regex]::Replace($scene, '(?m)^' + $key + '\s*=\s*[^;]+;', $key + ' = ' + $value + ';')
        }
        if ($name -eq 'box-storage') {
            # Illustration only: this carton is never added to the manufacturing model.
            $scene += "`ncolor([0.60, 0.38, 0.19]) translate([-60,-32.5,0]) cube([120,65,350]);"
        }
        Set-Content -Encoding UTF8 -LiteralPath $source -Value $scene
        $camera = '0,0,0,68,0,25,1000'
        if ($name -eq 'opposing-rows') { $camera = '0,0,0,50,0,55,1000' }
        if ($name -eq 'box-storage') { $camera = '0,0,0,60,0,30,1000' }
        $opaque = Join-Path $temporary "$name-opaque.png"
        & $OpenSCAD -o $opaque --imgsize 3300,2700 --camera $camera --autocenter --viewall --projection ortho --colorscheme Nature --render --hardwarnings $source | Out-Host
        if ($LASTEXITCODE -ne 0) { throw "OpenSCAD failed while rendering $name" }
        $transparent = Join-Path $temporary "$name.png"
        [VertuoTransparentPng]::Convert($opaque, $transparent, 3)
        Copy-Item -LiteralPath $transparent -Destination (Join-Path $PSScriptRoot "$name.png") -Force
    }
}
finally {
    # Remove only the unique temporary directory created by this invocation.
    if ((Split-Path $temporary -Parent) -eq $PSScriptRoot -and (Split-Path $temporary -Leaf) -like '.render-*') {
        Remove-Item -LiteralPath $temporary -Recurse -Force
    }
}
