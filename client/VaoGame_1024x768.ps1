# Mở game ở chế độ giao diện gốc "b" = 1024x768 (có sẵn trong Game.exe và ui.pak).
# Không sửa file gốc nào. config.ini chỉ được đổi tạm UiMode=c -> b lúc mở game,
# sau đó trả lại nguyên bản để KTTool/KTRes vẫn chạy như cũ.
$ErrorActionPreference = 'Stop'
$dir  = $PSScriptRoot
$cfg  = Join-Path $dir 'config.ini'
$game = Join-Path $dir 'Game.exe'

if (-not (Test-Path $game)) { Write-Host "Không thấy Game.exe trong $dir" -ForegroundColor Red; exit 1 }
if (-not (Test-Path $cfg))  { Write-Host "Không thấy config.ini trong $dir" -ForegroundColor Red; exit 1 }

$orig = [IO.File]::ReadAllBytes($cfg)
$text = [Text.Encoding]::Default.GetString($orig)
if ($text -notmatch '(?im)^\s*UiMode\s*=') { Write-Host 'config.ini không có dòng UiMode.' -ForegroundColor Red; exit 1 }
$new = [regex]::Replace($text, '(?im)^(\s*UiMode\s*=\s*)\w+', '${1}b')

function Restore-Config {
    $now = [IO.File]::ReadAllBytes($cfg)
    if ([Convert]::ToBase64String($now) -ne [Convert]::ToBase64String($orig)) {
        [IO.File]::WriteAllBytes($cfg, $orig)
        Write-Host 'Đã trả config.ini về như cũ.' -ForegroundColor Green
    }
}

try {
    [IO.File]::WriteAllBytes($cfg, [Text.Encoding]::Default.GetBytes($new))
    $p = Start-Process -FilePath $game -WorkingDirectory $dir -PassThru
    Write-Host "Đang mở game 1024x768 (pid $($p.Id))..."

    # Chờ game hiện cửa sổ (đã đọc xong cài đặt) rồi trả config.ini ngay
    $t = 0
    while (-not $p.HasExited -and $p.MainWindowHandle -eq 0 -and $t -lt 60) { Start-Sleep 1; $t++; $p.Refresh() }
    Start-Sleep 5
    Restore-Config

    Write-Host 'Cửa sổ này sẽ tự đóng khi thoát game (để trả lại cài đặt nếu game ghi đè).'
    $p.WaitForExit()
}
finally {
    Restore-Config
}
