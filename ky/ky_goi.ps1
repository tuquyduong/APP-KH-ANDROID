# Ký gói App Tứ Quý Đường trên máy của chủ quán (Windows 10 trở lên, PowerShell 5.1).
# Khoá và mật khẩu chỉ dùng trên máy này: không gửi đi đâu, không ghi ra tệp; khoá giải nén tạm bị xoá khi xong.
# Các biến KY_* chỉ để bài thử (ky/thu_ky.ps1) thay khoá giả vào.
& {
  $TEN_ZIP   = 'Khoa_App_Android_TuQuyDuong*.zip'
  $BI_DANH   = 'tuquyduong'
  $VAN_TAY   = '12:5C:98:0D:78:E9:65:37:D7:5E:9C:24:BA:B8:21:C6:E9:C0:95:0D:C2:87:90:D9:72:39:3A:D2:B2:CB:2C:03'  # khoá tải lên, công khai ở assetlinks.json
  $GOI_URL   = 'https://raw.githubusercontent.com/tuquyduong/APP-KH-ANDROID/3ede0b1e917fa1d9446a9e9088849fcea8f0664e/ket_qua/viec/AND-2-8/07a6a37cf4ba5e61396a185dd28362a6e5888fd2/ket-qua-35-com.android.chrome-b7/tuquyduong-1.1.0-chua-ky.aab'
  $GOI_SHA   = '3a234d86fab7974a5bf191fb5d4ff285acb69d9e2f5ba8370836bec535bda07a'
  $TEN_RA    = 'TuQuyDuong-1.1.0-da-ky.aab'
  $JDK_URL   = 'https://github.com/adoptium/temurin21-binaries/releases/download/jdk-21.0.5%2B11/OpenJDK21U-jdk_x64_windows_hotspot_21.0.5_11.zip'
  $JDK_SHA   = '6f09d4a3598542313cca1540106d537c7092a54e415d569f7b928160a90d3128'
  $SO_LAN_MK = 3

  $thu = [bool]$env:KY_THU
  if ($thu) { $VAN_TAY = $env:KY_VANTAY; if ($env:KY_GOI_URL) { $GOI_URL = $env:KY_GOI_URL } }
  $ErrorActionPreference = 'Stop'
  $ProgressPreference = 'SilentlyContinue'
  try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch { }
  [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
  Add-Type -AssemblyName System.IO.Compression.FileSystem

  # Phông chữ của cửa sổ PowerShell không vẽ được chữ Việt có dấu (ra ô vuông, đã chụp trên máy thử) nên hiện không dấu
  function KhongDau($chu) { ($chu.Normalize('FormD') -replace '\p{Mn}', '').Replace([char]0x111, 'd').Replace([char]0x110, 'D') }
  function Bao($chu, $mau = 'White') { Write-Host (KhongDau $chu) -ForegroundColor $mau }
  # Chạy lệnh Java, trả cả chữ lẫn mã thoát. Java hay ghi lời nhắc ra luồng lỗi, đó không phải hỏng
  function Java($lenh, $doi) {
    $ErrorActionPreference = 'Continue'
    $chu = & (Join-Path $jdk "bin\$lenh.exe") '-J-Duser.language=en' @doi 2>&1 | Out-String
    @{ chu = $chu; ma = $LASTEXITCODE }
  }
  function TaiVe($url, $toi, $sha, $ten) {
    if (-not ((Test-Path -LiteralPath $toi) -and (Get-FileHash -LiteralPath $toi -Algorithm SHA256).Hash -eq $sha)) {
      (New-Object Net.WebClient).DownloadFile($url, $toi)
    }
    if ((Get-FileHash -LiteralPath $toi -Algorithm SHA256).Hash -ne $sha) { Remove-Item -LiteralPath $toi -Force; throw "$ten tải về không đúng bản đã kiểm." }
  }

  $taiXuong = if ($thu) { $env:KY_TAIXUONG } else { (New-Object -ComObject Shell.Application).NameSpace('shell:Downloads').Self.Path }
  $manHinh = if ($thu) { $taiXuong } else { [Environment]::GetFolderPath('Desktop') }
  # Bộ công cụ Java, giữ lại cho lần sau. Java không chạy được từ thư mục có dấu (tên người dùng "Chủ Quán") nên khi đó để ở thư mục chung; khoá thì không bao giờ để đó
  $kho = Join-Path $(if ($env:LOCALAPPDATA -match '[^\x20-\x7E]') { $env:PUBLIC } else { $env:LOCALAPPDATA }) 'TQD_ky_goi'
  $tam = Join-Path $env:TEMP ('tqd_ky_' + [guid]::NewGuid().ToString('N'))
  $ra = Join-Path $taiXuong $TEN_RA
  $dangDung = Get-Location
  try {
    Bao ''; Bao 'KÝ GÓI APP TỨ QUÝ ĐƯỜNG 1.1.0' Yellow
    Bao 'Khoá và mật khẩu chỉ dùng trên máy này, không gửi đi đâu.'; Bao ''
    New-Item -ItemType Directory -Force $kho, $tam | Out-Null

    Bao '1/4  Tìm tệp khoá...'
    $zip = Get-ChildItem -LiteralPath $taiXuong, $manHinh -Filter $TEN_ZIP -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if (-not $zip) { throw 'Không thấy tệp Khoa_App_Android_TuQuyDuong.zip trong mục Tải xuống (Downloads) hay màn hình chính. Bạn chép tệp vào mục Tải xuống rồi dán lại dòng lệnh.' }
    Bao "     Thấy: $($zip.Name)" Green
    [IO.Compression.ZipFile]::ExtractToDirectory($zip.FullName, (Join-Path $tam 'khoa'))
    $khoa = Get-ChildItem -LiteralPath (Join-Path $tam 'khoa') -Recurse -File | Where-Object { $_.Extension -in '.jks', '.keystore', '.p12', '.pfx' } | Select-Object -First 1
    if (-not $khoa) { throw 'Trong tệp zip không có tệp khoá.' }
    Copy-Item -LiteralPath $khoa.FullName (Join-Path $tam 'khoa.ks')

    Bao '2/4  Tải bộ công cụ ký (khoảng 200 MB, chỉ lần đầu, chờ vài phút)...'
    $jdk = Join-Path $kho 'jdk'
    if (-not (Test-Path -LiteralPath (Join-Path $jdk 'xong.txt'))) {
      if (Test-Path -LiteralPath $jdk) { Remove-Item -LiteralPath $jdk -Recurse -Force }
      $jz = Join-Path $kho 'jdk.zip'
      TaiVe $JDK_URL $jz $JDK_SHA 'Bộ công cụ'
      $mo = Join-Path $kho 'mo'; if (Test-Path -LiteralPath $mo) { Remove-Item -LiteralPath $mo -Recurse -Force }
      [IO.Compression.ZipFile]::ExtractToDirectory($jz, $mo)
      Move-Item -LiteralPath (Get-ChildItem -LiteralPath $mo -Directory | Select-Object -First 1).FullName $jdk
      Remove-Item -LiteralPath $mo, $jz -Recurse -Force
      Set-Content -LiteralPath (Join-Path $jdk 'xong.txt') 'xong'
    }
    Bao '     Xong' Green

    Bao '3/4  Tải gói App chưa ký...'
    TaiVe $GOI_URL (Join-Path $tam 'goi.aab') $GOI_SHA 'Gói App'
    Bao '     Xong, đúng bản đã kiểm' Green

    Set-Location -LiteralPath $tam   # dùng tên tệp ngắn: tên người dùng có dấu thì Java không đọc được đường dẫn dài
    Bao '4/4  Ký gói. Mật khẩu nằm trong tệp DOC_KY.txt, cùng tệp zip khoá.'
    $duoc = $false
    for ($l = 1; $l -le $SO_LAN_MK -and -not $duoc; $l++) {
      if ($thu) { $env:TQD_MK = $env:KY_MK }
      else {
        $kin = Read-Host (KhongDau '     Dán mật khẩu (bấm chuột phải để dán) rồi bấm Enter') -AsSecureString
        $env:TQD_MK = (New-Object Net.NetworkCredential('', $kin)).Password.Trim()
      }
      if ($env:TQD_MK) {
        $x = Java 'keytool' @('-list', '-keystore', 'khoa.ks', '-alias', $BI_DANH, '-storepass:env', 'TQD_MK')
        $duoc = $x.ma -eq 0
        if (-not $duoc -and $x.chu -notmatch 'password') { throw "Không mở được khoá: $($x.chu.Trim())" }
      }
      if (-not $duoc) { Bao '     Mật khẩu chưa đúng, thử lại.' Red }
    }
    if (-not $duoc) { throw 'Mật khẩu chưa đúng. Bạn mở lại DOC_KY.txt xem, rồi dán lại dòng lệnh.' }
    $x = Java 'jarsigner' @('-keystore', 'khoa.ks', '-storepass:env', 'TQD_MK', '-sigalg', 'SHA256withRSA', '-digestalg', 'SHA-256', 'goi.aab', $BI_DANH)
    if ($x.ma -ne 0) { throw "Ký không được: $($x.chu.Trim())" }
    $x = Java 'jarsigner' @('-verify', 'goi.aab')
    if ($x.ma -ne 0 -or $x.chu -notmatch 'jar verified') { throw 'Gói ký xong nhưng kiểm lại không đạt.' }
    $x = Java 'keytool' @('-printcert', '-jarfile', 'goi.aab')
    if (-not $x.chu.Contains($VAN_TAY)) { throw 'Đây không phải khoá của App Tứ Quý Đường.' }
    Copy-Item -LiteralPath 'goi.aab' $ra -Force
    Bao ''; Bao 'XONG. Gói đã ký, đúng khoá của quán:' Green; Bao "     $ra" Green
    Bao 'Bước kế tiếp: tải tệp này lên Play Console theo hướng dẫn trong chat.'
    if (-not $thu) { Start-Process explorer.exe "/select,`"$ra`"" }
  } catch {
    Bao ''; Bao "CHƯA KÝ ĐƯỢC: $($_.Exception.Message)" Red
    Bao 'Bạn chụp màn hình này gửi vào chat (mật khẩu không hiện ở đây).'
  } finally {
    Set-Location $dangDung
    Remove-Item Env:\TQD_MK -ErrorAction SilentlyContinue
    if (Test-Path -LiteralPath $tam) { Remove-Item -LiteralPath $tam -Recurse -Force }
  }
}
