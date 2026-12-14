$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'windows_runtime_files.ps1')
$project = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$fixture = Join-Path $project ('build/runtime-file-test-' + [guid]::NewGuid().ToString('N'))
$expected = @('plana_app_for_windows.exe', 'flutter_windows.dll', 'native_assets.json', 'data/app.so', 'data/icudtl.dat', 'data/flutter_assets/assets/icon.png')
$expected += @($planaWorkshopScripts | ForEach-Object { "tools/idea/$_" })
$expected += 'tools/idea/materials.zip'
$engineSources = @(Get-ChildItem -LiteralPath (Join-Path $project 'windows/workshop') -File |
    Where-Object { $_.Extension -in @('.py','.js','.cjs') } | ForEach-Object { $_.Name })
if (Compare-Object $planaWorkshopScripts $engineSources) { throw 'Workshop script allowlist does not match the engine sources' }
$private = @('output/2026-10-03/personal.png', 'output/2026-10-03/personal.json', '作品/2026-10-03/personal.png', '作品/2026-10-03/personal.json', 'settings.json', 'bot_session.json', 'flutter_secure_storage.dat', 'logs/last.log', 'source-backup.zip')
$private += @('tools/idea/idea-library.json', 'tools/idea/.data-work/constellation-session.json',
    'tools/idea/extra.py', 'tools/idea/__pycache__/worker.pyc', 'tools/external_oc/guest/source.json',
    'tools/idea/private.zip', 'tools/idea/backup/materials.zip')
try {
    foreach ($name in ($expected + $private)) {
        $path = Join-Path $fixture $name
        New-Item -ItemType Directory -Path (Split-Path $path -Parent) -Force | Out-Null
        Set-Content -LiteralPath $path -Value 'packaging fixture only'
    }
    $actual = @(Get-PlanaRuntimeFiles $fixture | ForEach-Object { $_.FullName.Substring($fixture.Length + 1).Replace('\', '/') })
    if (@(Compare-Object ($expected | Sort-Object) ($actual | Sort-Object)).Count -ne 0) {
        throw 'Runtime whitelist included private files or omitted runtime files'
    }
    Write-Output "PASS: $($expected.Count) runtime files included; $($private.Count) adjacent private files excluded."
    $publicSource = @('windows/workshop/README.md', 'windows/workshop/materials.zip', 'assets/prompts/nai5.json', 'lib/main.dart', 'test/fixtures/drive_vault_v1.json')
    $publicSource += @($planaWorkshopScripts | ForEach-Object { "windows/workshop/$_" })
    foreach ($name in $publicSource) {
        if (!(Test-PlanaSourceFile $name)) { throw "Missing source: $name" }
    }
    $privateSource = @('windows/workshop/extra.py', 'windows/workshop/idea-catalog-secret.json', 'windows/workshop/.data-work/preview.png',
        'test/external_oc/local/portraits/private.png', 'tool\local\registration.txt', 'tools/client_secret-test.json',
        'assets/idea-workshop/idea-relations.json.gz', 'tools/codex-local/endpoint.json', 'test/settings.json',
        'tool/.env', 'test/legacy.hive', 'windows/workshop/private.zip', 'windows/workshop/backup/materials.zip', 'tools/materials.zip')
    foreach ($name in $privateSource) {
        if (Test-PlanaSourceFile $name) { throw "Personal file in source package: $name" }
    }
    Write-Output 'PASS: source archive includes engine code and public materials, excluding personal archives, catalogs, portraits and settings.'
} finally {
    $checked = [IO.Path]::GetFullPath($fixture)
    $boundary = [IO.Path]::GetFullPath((Join-Path $project 'build')) + [IO.Path]::DirectorySeparatorChar
    if (!$checked.StartsWith($boundary, [StringComparison]::OrdinalIgnoreCase)) { throw 'Unsafe fixture path' }
    if (Test-Path -LiteralPath $checked) { Remove-Item -LiteralPath $checked -Recurse -Force }
}
