# Run with Windows PowerShell 5.1, as used by start.bat. All app/build work is
# simulated in a fresh temporary workspace; the real app and user data are untouched.
$ErrorActionPreference = 'Stop'
$testRoot = Join-Path ([IO.Path]::GetTempPath()) ('plana-launcher-test-' + [Guid]::NewGuid().ToString('N'))
$fixture = Join-Path $testRoot '中文 & (with spaces)'
$project = Join-Path $fixture 'plana-app-windows'
$sdk = Join-Path $testRoot 'fake-sdk'
$trace = Join-Path $testRoot 'build-calls.txt'
$launches = Join-Path $testRoot 'app-starts.txt'
$launcher = Join-Path $project 'tool/start_windows.ps1'
$exe = Join-Path $project 'build/windows/x64/runner/Release/plana_app_for_windows.exe'
$psExe = Join-Path $PSHOME 'powershell.exe'
$previousFlutter = $env:FLUTTER_ROOT

function Assert-That([bool]$Condition, [string]$Message) {
    if (!$Condition) { throw "FAIL: $Message" }
    Write-Host "PASS: $Message"
}
function Invoke-Launcher([string[]]$Flags = @(), [int]$ExpectedExit = 0) {
    & $psExe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $launcher @Flags | Out-Host
    Assert-That ($LASTEXITCODE -eq $ExpectedExit) "launcher exit code $ExpectedExit"
}
function Count-Builds {
    return @(Get-Content -LiteralPath $trace | Where-Object { $_ -eq 'build' }).Count
}
function Last-Session {
    $file = Get-ChildItem -LiteralPath (Join-Path $fixture 'logs') -Filter '*-launcher.log' |
        Sort-Object Name | Select-Object -Last 1
    return Get-Content -LiteralPath $file.FullName -Raw
}

try {
    foreach ($path in @("$project/tool", "$project/lib", "$project/windows/workshop", "$sdk/bin")) {
        New-Item -ItemType Directory -Path $path -Force | Out-Null
    }
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'start_windows.ps1') -Destination $launcher
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'windows_runtime_files.ps1') -Destination (Join-Path $project 'tool/windows_runtime_files.ps1')
    . (Join-Path $PSScriptRoot 'windows_runtime_files.ps1')
    foreach ($name in $planaWorkshopFiles) {
        Set-Content -LiteralPath "$project/windows/workshop/$name" -Value 'fixture v1'
    }
    Set-Content -LiteralPath "$project/pubspec.yaml" -Value 'name: launcher_fixture'
    Set-Content -LiteralPath "$project/lib/main.dart" -Value 'fixture v1'
    Add-Type -TypeDefinition @'
using System;
using System.IO;
using System.Diagnostics;
using System.Threading;
public class LauncherFixture {
    [STAThread] public static int Main(string[] args) {
        if (args.Length == 1 && args[0] == "--build-output") {
            var output = System.Text.Encoding.UTF8.GetBytes("\u250C\u2500\u2510 \u2713 \u6784\u5EFA OK\r\n");
            Console.OpenStandardOutput().Write(output, 0, output.Length);
            var error = System.Text.Encoding.UTF8.GetBytes("\u8BCA\u65AD stderr\r\n");
            Console.OpenStandardError().Write(error, 0, error.Length);
            return 0;
        }
        File.AppendAllText(Environment.GetEnvironmentVariable("PLANA_TEST_STARTS"), Process.GetCurrentProcess().Id + "\n");
        Console.WriteLine("fixture stdout");
        Console.Error.WriteLine("fixture stderr");
        int hold;
        if (Int32.TryParse(Environment.GetEnvironmentVariable("PLANA_TEST_HOLD"), out hold)) Thread.Sleep(hold);
        int code;
        return Int32.TryParse(Environment.GetEnvironmentVariable("PLANA_TEST_EXIT"), out code) ? code : 0;
    }
}
'@ -OutputAssembly (Join-Path $sdk 'fixture.exe') -OutputType WindowsApplication
    @'
@echo off
if "%1"=="pub" goto pub
if "%1"=="build" goto build
exit /b 9
:pub
echo pub>>"%PLANA_TEST_TRACE%"
if not exist ".dart_tool" mkdir ".dart_tool"
echo {"packages":[]} > ".dart_tool\package_config.json"
exit /b 0
:build
echo build>>"%PLANA_TEST_TRACE%"
"%~dp0..\fixture.exe" --build-output
if defined PLANA_TEST_BUILD_FAIL exit /b 8
if not exist "build\windows\x64\runner\Release\data" mkdir "build\windows\x64\runner\Release\data"
copy /y "%~dp0..\fixture.exe" "build\windows\x64\runner\Release\plana_app_for_windows.exe" >nul
echo runtime>"build\windows\x64\runner\Release\flutter_windows.dll"
echo snapshot>"build\windows\x64\runner\Release\data\app.so"
echo icu>"build\windows\x64\runner\Release\data\icudtl.dat"
if not exist "build\windows\x64\runner\Release\tools\idea" mkdir "build\windows\x64\runner\Release\tools\idea"
copy /y "windows\workshop\*.*" "build\windows\x64\runner\Release\tools\idea\" >nul
exit /b 0
'@ | Set-Content -LiteralPath "$sdk/bin/flutter.bat" -Encoding ASCII
    $env:FLUTTER_ROOT = $sdk
    $env:PLANA_TEST_TRACE = $trace
    $env:PLANA_TEST_STARTS = $launches

    $originalEncoding = [Console]::OutputEncoding
    try {
        [Console]::OutputEncoding = [Text.Encoding]::GetEncoding(936)
        $consoleLines = @(& $launcher -BuildOnly -Offline 6>&1)
        $legacyResult = $LASTEXITCODE
        $restoredCodePage = [Console]::OutputEncoding.CodePage
    } finally { [Console]::OutputEncoding = $originalEncoding }
    Assert-That ($legacyResult -eq 0) 'build completes with a GBK console'
    Assert-That ($restoredCodePage -eq 936) 'launcher restores the original console encoding'
    $consoleText = $consoleLines -join [Environment]::NewLine
    Write-Host $consoleText
    Assert-That ((Count-Builds) -eq 1) 'first run builds in a path with Unicode, spaces and shell metacharacters'
    $build = Get-ChildItem -LiteralPath (Join-Path $fixture 'logs') -Filter '*-build.log' | Select-Object -First 1
    $logged = [IO.File]::ReadAllText($build.FullName, [Text.UTF8Encoding]::new($false, $true))
    $expected = -join @([char]0x250C, [char]0x2500, [char]0x2510, ' ', [char]0x2713, ' ', [char]0x6784, [char]0x5EFA, ' OK')
    Assert-That ($consoleText.Contains($expected)) 'UTF-8 Flutter banner reaches the console from a GBK session'
    Assert-That ($logged.Contains($expected)) 'UTF-8 box drawing, checkmark and Chinese stdout survive native capture'
    Assert-That ($logged.Contains((-join @([char]0x8BCA, [char]0x65AD, ' stderr')))) 'UTF-8 diagnostics on stderr reach the build log'
    Invoke-Launcher -Flags @('-BuildOnly')
    Assert-That ((Count-Builds) -eq 1) 'unchanged source skips build'
    # Only a full launcher workspace ships the batch wrapper above the project.
    $batch = Join-Path $PSScriptRoot '../../start.bat'
    if (Test-Path -LiteralPath $batch -PathType Leaf) {
        Copy-Item -LiteralPath $batch -Destination (Join-Path $fixture 'start.bat')
        Push-Location -LiteralPath $testRoot
        try {
            & $env:ComSpec /d /c ('call "{0}" -BuildOnly' -f (Join-Path $fixture 'start.bat')) | Out-Host
            Assert-That ($LASTEXITCODE -eq 0) 'start.bat resolves its own directory'
        } finally { Pop-Location }
    } else {
        Write-Host 'SKIP: optional start.bat wrapper is not part of this checkout.'
    }

    Set-Content -LiteralPath "$project/lib/main.dart" -Value 'fixture v2'
    Invoke-Launcher -Flags @('-BuildOnly')
    Assert-That ((Count-Builds) -eq 2) 'source edit rebuilds'
    Set-Content -LiteralPath "$project/windows/workshop/idea-engine.js" -Value 'fixture v2'
    Invoke-Launcher -Flags @('-BuildOnly')
    Assert-That ((Count-Builds) -eq 3) 'workshop-only edit rebuilds'
    $engine = Join-Path (Split-Path $exe -Parent) 'tools/idea/idea-engine.js'
    Assert-That ((Get-Content -LiteralPath $engine) -eq 'fixture v2') 'the updated script reaches the release'
    Remove-Item -LiteralPath $engine
    Invoke-Launcher -Flags @('-BuildOnly')
    Assert-That ((Count-Builds) -eq 4) 'missing workshop script invalidates the cache'
    Set-Content -LiteralPath "$project/windows/workshop/materials.zip" -Value 'library v2'
    Invoke-Launcher -Flags @('-BuildOnly')
    Assert-That ((Count-Builds) -eq 5) 'material library edit rebuilds'
    $library = Join-Path (Split-Path $exe -Parent) 'tools/idea/materials.zip'
    Assert-That ((Get-Content -LiteralPath $library) -eq 'library v2') 'the updated library reaches the release'
    Remove-Item -LiteralPath $library
    Invoke-Launcher -Flags @('-BuildOnly')
    Assert-That ((Count-Builds) -eq 6) 'missing material library invalidates the cache'
    Add-Content -LiteralPath "$project/pubspec.yaml" -Value '# dependency change'
    Invoke-Launcher -Flags @('-BuildOnly')
    Assert-That (@(Get-Content -LiteralPath $trace | Where-Object { $_ -eq 'pub' }).Count -eq 2) 'dependency edit resolves packages again'

    $beforeLocaleBuilds = Count-Builds
    Set-Content -LiteralPath "$project/l10n.yaml" -Value 'arb-dir: lib/l10n'
    Invoke-Launcher -Flags @('-BuildOnly')
    Assert-That ((Count-Builds) -eq ($beforeLocaleBuilds + 1)) 'localization configuration edit rebuilds'
    Assert-That (@(Get-Content -LiteralPath $trace | Where-Object { $_ -eq 'pub' }).Count -eq 2) 'localization configuration does not re-resolve dependencies'

    $stamp = Join-Path $project 'build/launcher/build.json'
    $stampHash = (Get-FileHash -LiteralPath $stamp).Hash
    Add-Content -LiteralPath "$project/lib/main.dart" -Value 'fixture v3'
    $env:PLANA_TEST_BUILD_FAIL = '1'
    Invoke-Launcher -Flags @('-BuildOnly') -ExpectedExit 1
    Assert-That ((Get-FileHash -LiteralPath $stamp).Hash -eq $stampHash) 'failed build does not mark stale output current'
    $env:PLANA_TEST_BUILD_FAIL = $null
    Invoke-Launcher -Flags @('-BuildOnly')
    $buildCount = Count-Builds
    Add-Content -LiteralPath $exe -Value 'changed executable'
    Invoke-Launcher -Flags @('-BuildOnly')
    Assert-That ((Count-Builds) -eq ($buildCount + 1)) 'modified executable is rebuilt'

    Invoke-Launcher
    Assert-That ((Last-Session) -match 'code=0, hex=0x00000000') 'normal process exit is recorded'
    $stderr = Get-ChildItem -LiteralPath (Join-Path $fixture 'logs') -Filter '*-stderr.log' |
        Sort-Object Name | Select-Object -Last 1
    Assert-That ((Get-Content -LiteralPath $stderr.FullName -Raw) -match 'fixture stderr') 'stderr is captured'
    $env:PLANA_TEST_EXIT = '7'
    Invoke-Launcher -ExpectedExit 1
    Assert-That ((Last-Session) -match 'code=7, hex=0x00000007') 'abnormal process exit is recorded'
    $env:PLANA_TEST_EXIT = $null

    $startCount = @(Get-Content -LiteralPath $launches).Count
    $env:PLANA_TEST_HOLD = '7000'
    $worker = Start-Process -FilePath $psExe -ArgumentList @('-NoLogo', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ('"{0}"' -f $launcher)) -WindowStyle Hidden -PassThru
    try {
        $null = $worker.Handle
        $deadline = (Get-Date).AddSeconds(15)
        while (@(Get-Content -LiteralPath $launches).Count -eq $startCount -and (Get-Date) -lt $deadline) {
            Start-Sleep -Milliseconds 100
        }
        Assert-That (@(Get-Content -LiteralPath $launches).Count -eq ($startCount + 1)) 'background launch started'
        Invoke-Launcher
        Assert-That (@(Get-Content -LiteralPath $launches).Count -eq ($startCount + 1)) 'duplicate launch reuses running app'
        Assert-That ($worker.WaitForExit(20000)) 'launcher waits for application shutdown'
        Assert-That ($worker.ExitCode -eq 0) 'launcher exits cleanly after app closes'
    } finally { $worker.Dispose() }
    Write-Host "All launcher checks passed. Fixture: $fixture"
} finally {
    $env:FLUTTER_ROOT = $previousFlutter
    foreach ($key in @('PLANA_TEST_TRACE', 'PLANA_TEST_STARTS', 'PLANA_TEST_BUILD_FAIL', 'PLANA_TEST_EXIT', 'PLANA_TEST_HOLD')) {
        [Environment]::SetEnvironmentVariable($key, $null, 'Process')
    }
}
