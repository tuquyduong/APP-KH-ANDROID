# Bài thử ky_goi.ps1 bằng khoá GIẢ, chạy trên máy Windows của GitHub (PowerShell 5.1). Không đụng khoá thật.
$ErrorActionPreference = 'Continue'; $ProgressPreference = 'SilentlyContinue'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$dat = 0; $hong = 0
function Kiem($ten, $dung) { if ($dung) { $script:dat++; Write-Host "  [dat]  $ten" } else { $script:hong++; Write-Host "  [HONG] $ten" } }
$goc = 'C:\thu_ky'; Remove-Item $goc -Recurse -Force -ErrorAction SilentlyContinue; New-Item -ItemType Directory $goc | Out-Null
$kt = Join-Path $env:JAVA_HOME 'bin\keytool.exe'; $js = Join-Path $env:JAVA_HOME 'bin\jarsigner.exe'
$MK = 'mat-khau thu $1%2&"3'.Replace('"', '')
function TaoKhoa($ten, $kieu) {
  $f = "$goc\$ten"; $env:MKT = $MK
  & $kt -genkeypair -keystore $f -storetype $kieu -alias tuquyduong -storepass:env MKT -keypass:env MKT -keyalg RSA -keysize 2048 -validity 9999 -dname 'CN=Thu' 2>&1 | Out-Null
  $v = (& $kt -list -v -keystore $f -storepass:env MKT 2>&1 | Out-String) -match 'SHA256: ([0-9A-F:]{95})'; $Matches[1]
}
$vtA = TaoKhoa 'a.jks' 'PKCS12'; $vtJ = TaoKhoa 'j.jks' 'JKS'; $vtB = TaoKhoa 'b.keystore' 'PKCS12'
function TaoZip($thuMuc, $khoa, $ten = 'Khoa_App_Android_TuQuyDuong.zip') {
  $n = "$goc\nen_" + [guid]::NewGuid().ToString('N'); New-Item -ItemType Directory "$n\Khoa App" -Force | Out-Null
  Copy-Item "$goc\$khoa" "$n\Khoa App\khoa_$khoa"; Set-Content "$n\Khoa App\DOC_KY.txt" 'giả'
  [IO.Compression.ZipFile]::CreateFromDirectory($n, (Join-Path $thuMuc $ten)); Remove-Item $n -Recurse -Force
}
# Chạy đúng cách chủ quán chạy: nạp chữ của tệp rồi iex, trong một PowerShell 5.1 riêng
function Chay($nha, $vt, $mk, $tep = "$PSScriptRoot\ky_goi.ps1", $goiUrl = '') {
  New-Item -ItemType Directory -Force "$nha\Tai xuong", "$nha\Temp" | Out-Null
  $env:KY_THU = '1'; $env:KY_VANTAY = $vt; $env:KY_MK = $mk; $env:KY_TAIXUONG = "$nha\Tai xuong"; $env:KY_GOI_URL = $goiUrl
  $luuT = $env:TEMP; $luuL = $env:LOCALAPPDATA; $env:TEMP = "$nha\Temp"; $env:LOCALAPPDATA = $script:noiJdk; $env:TEP = $tep
  $r = powershell -NoProfile -Command 'Invoke-Expression ([IO.File]::ReadAllText($env:TEP)); (''MK_CON=['' + $env:TQD_MK + '']'')' 2>&1 | Out-String
  $env:TEMP = $luuT; $env:LOCALAPPDATA = $luuL; Remove-Item Env:\KY_*
  @{ chu = $r; ra = "$nha\Tai xuong\TuQuyDuong-1.1.0-da-ky.aab"; sach = -not (Get-ChildItem "$nha\Temp" -Filter 'tqd_ky_*' -ErrorAction SilentlyContinue) }
}
function NoiDung($aab) {
  $z = [IO.Compression.ZipFile]::OpenRead($aab); $h = [Security.Cryptography.SHA256]::Create()
  $d = $z.Entries | Where-Object { $_.FullName -notlike 'META-INF/*' } | Sort-Object FullName | ForEach-Object { $s = $_.Open(); $_.FullName + [BitConverter]::ToString($h.ComputeHash($s)); $s.Dispose() }
  $z.Dispose(); $d -join "`n"
}
$script:noiJdk = "$goc\Chủ Quán\Local"; New-Item -ItemType Directory $script:noiJdk -Force | Out-Null

Write-Host '== Ký đúng, tên người dùng có dấu và khoảng trắng'
$n = "$goc\Chủ Quán"; New-Item -ItemType Directory "$n\Tai xuong" -Force | Out-Null; TaoZip "$n\Tai xuong" 'a.jks'
$k = Chay $n $vtA $MK; Write-Host $k.chu
Kiem 'báo XONG' ($k.chu -cmatch 'XONG\. Goi da ky')
Kiem 'có tệp đã ký' (Test-Path -LiteralPath $k.ra)
Kiem 'khoá tạm đã xoá' $k.sach
Kiem 'mật khẩu không còn trong phiên' ($k.chu -match 'MK_CON=\[\]')
Kiem 'chữ hiện ra không có dấu' ($k.chu -cnotmatch '[^\x00-\x7E]')
Kiem 'mật khẩu không hiện ra màn' (-not $k.chu.Contains($MK))
if (Test-Path -LiteralPath $k.ra) {
  Copy-Item -LiteralPath $k.ra "$goc\ra.aab"
  $v = & $js -verify -verbose -certs "$goc\ra.aab" 2>&1 | Out-String
  Kiem 'jarsigner nhận chữ ký' ($v -match 'jar verified')
  Kiem 'đúng vân tay khoá giả A' ((& $kt -printcert -jarfile "$goc\ra.aab" 2>&1 | Out-String).Contains($vtA))
  $u = [regex]::Match([IO.File]::ReadAllText("$PSScriptRoot\ky_goi.ps1"), "GOI_URL\s+= '([^']+)'").Groups[1].Value
  (New-Object Net.WebClient).DownloadFile($u, "$goc\goc.aab")
  Kiem 'nội dung App y nguyên sau khi ký' ((NoiDung "$goc\goc.aab") -eq (NoiDung "$goc\ra.aab"))
}
Kiem 'tên có dấu: không để bộ công cụ vào thư mục có dấu' (-not (Test-Path -LiteralPath "$script:noiJdk\TQD_ky_goi"))
$script:noiJdk = "$goc\noi khong dau"; New-Item -ItemType Directory $script:noiJdk -Force | Out-Null
Write-Host '== Tên người dùng không dấu (có khoảng trắng), đã có tệp cũ, khoá kiểu JKS cũ'
$n2 = "$goc\hai"; New-Item -ItemType Directory "$n2\Tai xuong" -Force | Out-Null; TaoZip "$n2\Tai xuong" 'j.jks' 'Khoa_App_Android_TuQuyDuong (1).zip'; Set-Content "$n2\Tai xuong\TuQuyDuong-1.1.0-da-ky.aab" 'cu'
$k = Chay $n2 $vtJ $MK; Kiem 'khoá JKS, tên zip có (1): ký được, đè tệp cũ' (($k.chu -cmatch 'XONG\. Goi da ky') -and (Get-Item $k.ra).Length -gt 1MB)

function KhongRa($ten, $k, $cau) { Kiem "$ten`: báo đúng lý do" ($k.chu -match $cau); Kiem "$ten`: KHÔNG ra tệp" (-not (Test-Path -LiteralPath $k.ra)); Kiem "$ten`: khoá tạm đã xoá" $k.sach }
Write-Host '== Các trường hợp phải dừng'
$s = "$goc\saimk"; New-Item -ItemType Directory "$s\Tai xuong" -Force | Out-Null; TaoZip "$s\Tai xuong" 'a.jks'; KhongRa 'sai mật khẩu' (Chay $s $vtA 'sai-mat-khau') 'Mat khau chua dung. Ban mo lai'
$s = "$goc\saikhoa"; New-Item -ItemType Directory "$s\Tai xuong" -Force | Out-Null; TaoZip "$s\Tai xuong" 'b.keystore'; KhongRa 'khoá khác' (Chay $s $vtA $MK) 'khong phai khoa cua App'
[IO.File]::WriteAllBytes("$goc\sua.aab", ([IO.File]::ReadAllBytes("$goc\goc.aab") + [byte]0)); $url = 'file:///C:/thu_ky/sua.aab'
$s = "$goc\suagoi"; New-Item -ItemType Directory "$s\Tai xuong" -Force | Out-Null; TaoZip "$s\Tai xuong" 'a.jks'; KhongRa 'gói bị sửa' (Chay $s $vtA $MK "$PSScriptRoot\ky_goi.ps1" $url) 'Goi App tai ve khong dung'
$s = "$goc\thieu"; KhongRa 'thiếu tệp khoá' (Chay $s $vtA $MK) 'Khong thay tep Khoa_App'

Write-Host '== Đột biến: gỡ từng phép kiểm thì phải ra tệp sai (bài trên bắt được)'
function DotBien($ten, $cu, $moi) { $c = [IO.File]::ReadAllText("$PSScriptRoot\ky_goi.ps1"); if (($c.Split(@($cu), 'None').Count) -ne 2) { Kiem "đột biến $ten neo đúng một chỗ" $false; return }; [IO.File]::WriteAllText("$goc\db_$ten.ps1", $c.Replace($cu, $moi)); "$goc\db_$ten.ps1" }
$f = DotBien 'vantay' 'if (-not $x.chu.Contains($VAN_TAY))' 'if ($false)'
$s = "$goc\db1"; New-Item -ItemType Directory "$s\Tai xuong" -Force | Out-Null; TaoZip "$s\Tai xuong" 'b.keystore'; $k = Chay $s $vtA $MK $f; Kiem 'bỏ kiểm vân tay: khoá khác lọt' (Test-Path -LiteralPath $k.ra)
$f = DotBien 'goi' 'if ((Get-FileHash -LiteralPath $toi -Algorithm SHA256).Hash -ne $sha)' 'if ($false)'
$s = "$goc\db2"; New-Item -ItemType Directory "$s\Tai xuong" -Force | Out-Null; TaoZip "$s\Tai xuong" 'a.jks'; $k = Chay $s $vtA $MK $f $url; Kiem 'bỏ kiểm gói: gói bị sửa lọt' (Test-Path -LiteralPath $k.ra)
$f = DotBien 'thumuc' '$env:PUBLIC' '$env:LOCALAPPDATA'
$luu = $script:noiJdk; $script:noiJdk = "$goc\Chủ Quán\Local"; $s = "$goc\db4"; New-Item -ItemType Directory "$s\Tai xuong" -Force | Out-Null; TaoZip "$s\Tai xuong" 'a.jks'; $k = Chay $s $vtA $MK $f; $script:noiJdk = $luu; Kiem 'để Java ở thư mục có dấu: ký hỏng' (-not (Test-Path -LiteralPath $k.ra))
$f = DotBien 'don' 'if (Test-Path -LiteralPath $tam) { Remove-Item -LiteralPath $tam -Recurse -Force }' ''
$s = "$goc\db3"; New-Item -ItemType Directory "$s\Tai xuong" -Force | Out-Null; TaoZip "$s\Tai xuong" 'a.jks'; $k = Chay $s $vtA 'sai' $f; Kiem 'bỏ dọn: khoá tạm nằm lại' (-not $k.sach)
Write-Host "KY: $dat dat, $hong hong"; exit ([int]($hong -gt 0))
