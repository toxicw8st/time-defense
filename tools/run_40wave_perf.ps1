param(
	[string]$GodotExe = "C:\Users\toxic\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe",
	[switch]$Headless
)

$ErrorActionPreference = "Stop"
$argsList = @("--path", ".")
if ($Headless) {
	$argsList += "--headless"
} else {
	$argsList += @("--disable-vsync", "--resolution", "1280x720")
}
$argsList += @("res://tests/test_step9.tscn", "--quit-after", "6000")

Write-Host "Running TimeDefense Full 40-Wave + Endless Integration & Perf Benchmark..." -ForegroundColor Cyan
$prevPref = $ErrorActionPreference
$ErrorActionPreference = "Continue"
$out = & $GodotExe @argsList 2>&1
$code = $LASTEXITCODE
$ErrorActionPreference = $prevPref
$out | ForEach-Object { Write-Host $_ }
$text = ($out | Out-String)
if ($code -ne 0 -or ($text -match "SCRIPT ERROR|TEST_STEP9_FAIL|STEP9_FAILED_COUNT") -or -not ($text -match "STEP9_40WAVE_ENDLESS_PERF_PASSED")) {
	Write-Error "40-Wave Integration & Perf Benchmark FAILED (exit code $code)"
	exit 1
}
Write-Host "40-Wave Integration & Perf Benchmark PASSED!" -ForegroundColor Green
