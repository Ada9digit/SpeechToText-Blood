# Opens stt-gui.exe in $Dir, chooses the audio with "Pilih...", clicks "Transkripsikan", and saves
# screenshots to docs/. Fails if the file chooser does not hand the path back.
param([string]$Dir)
$ErrorActionPreference = 'Stop'
Set-DisplayResolution -Width 1920 -Height 1080 -Force | Out-Null
Add-Type -AssemblyName System.Drawing
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class W {
  [StructLayout(LayoutKind.Sequential)] public struct R { public int L, T, Rt, B; }
  [StructLayout(LayoutKind.Sequential)] public struct P { public int X, Y; }
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out R r);
  [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr h, ref P p);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, int x, int y, uint d, IntPtr e);
}
"@
New-Item -ItemType Directory -Force docs | Out-Null
$app = Start-Process -FilePath "$Dir\stt-gui.exe" -PassThru
Start-Sleep 8
$app.Refresh()
if ($app.HasExited -or $app.MainWindowHandle -eq 0) { throw 'the window did not open' }
$h = $app.MainWindowHandle
[W]::SetForegroundWindow($h) | Out-Null
function Shot($name) {
  $r = New-Object W+R; [W]::GetWindowRect($h, [ref]$r) | Out-Null
  $b = New-Object Drawing.Bitmap ($r.Rt - $r.L), ($r.B - $r.T)
  $g = [Drawing.Graphics]::FromImage($b); $g.CopyFromScreen($r.L, $r.T, 0, 0, $b.Size)
  $b.Save("$PWD\docs\$name.png"); $g.Dispose(); $b.Dispose()
}
function Click($x, $y) {
  $p = New-Object W+P; $p.X = $x; $p.Y = $y
  [W]::ClientToScreen($h, [ref]$p) | Out-Null
  [W]::SetCursorPos($p.X, $p.Y) | Out-Null; Start-Sleep 1
  [W]::mouse_event(2, 0, 0, 0, [IntPtr]::Zero); Start-Sleep -Milliseconds 120; [W]::mouse_event(4, 0, 0, 0, [IntPtr]::Zero)
}
Add-Type -AssemblyName System.Windows.Forms
[Drawing.Icon]::ExtractAssociatedIcon("$Dir\stt-gui.exe").ToBitmap().Save("$PWD\docs\ui-exe-icon.png")

Click 480 193   # Pilih...
Start-Sleep 8
$screen = New-Object Drawing.Bitmap 1920, 1080
$g = [Drawing.Graphics]::FromImage($screen); $g.CopyFromScreen(0, 0, 0, 0, $screen.Size)
$screen.Save("$PWD\docs\ui-dialog.png"); $g.Dispose(); $screen.Dispose()
[Windows.Forms.SendKeys]::SendWait("$Dir\rekaman.wav{ENTER}")
Start-Sleep 5
Shot 'ui-idle'
$picked = Get-Content -Raw "$env:TEMP\stt_blood_$($app.Id)\pick.txt" -ErrorAction SilentlyContinue
if ("$picked".Trim() -ne "$Dir\rekaman.wav") { throw "the file chooser returned '$picked'" }

Click 280 552   # Transkripsikan
Start-Sleep 4
Shot 'ui-running'
Start-Sleep 75
Shot 'ui-result'
Click 116 662   # Periksa pembaruan
Start-Sleep 30
Shot 'ui-update'
$app.Kill()
