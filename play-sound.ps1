# Plays a sound at a fixed volume (used by the Stop hook in settings.json).
# Volume is 0.0 to 1.0 and is applied to this player, so it stays the same no matter how the app was last used.
# Note: it is relative to the Windows master volume; the master level itself is not changed.
param(
    [string]$Path = 'C:/Windows/Media/Windows Logon.wav',
    [double]$Volume = 0.5
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName presentationCore
$player = New-Object System.Windows.Media.MediaPlayer
$player.Open([Uri]::new((Resolve-Path -LiteralPath $Path).Path))
$player.Volume = [math]::Min(1.0, [math]::Max(0.0, $Volume))

# Wait for the file to load so we know its length, then play it to the end.
$deadline = [DateTime]::UtcNow.AddSeconds(5)
while (-not $player.NaturalDuration.HasTimeSpan -and [DateTime]::UtcNow -lt $deadline) { Start-Sleep -Milliseconds 50 }
$player.Play()
if ($player.NaturalDuration.HasTimeSpan) { Start-Sleep -Milliseconds ([int]$player.NaturalDuration.TimeSpan.TotalMilliseconds + 200) }
$player.Close()
