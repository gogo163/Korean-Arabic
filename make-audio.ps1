# حطه في فولدر المشروع (جنب premium.html و topik-premium.js) وشغله
Add-Type -AssemblyName System.Speech
$s = New-Object System.Speech.Synthesis.SpeechSynthesizer
$v = $s.GetInstalledVoices() | Where-Object { $_.VoiceInfo.Culture.Name -eq 'ko-KR' } | Select-Object -First 1
if (-not $v) { Write-Host 'No Korean SAPI voice found'; exit }
$s.SelectVoice($v.VoiceInfo.Name)
$s.Rate = -1
function Save($path, $text) {
  $s.SetOutputToWaveFile($path); $s.Speak($text); $s.SetOutputToNull(); Write-Host $path
}
New-Item -ItemType Directory -Force "$PSScriptRoot\audio\premium", "$PSScriptRoot\audio\topic" | Out-Null

$html = Get-Content "$PSScriptRoot\premium.html" -Raw -Encoding UTF8
foreach ($name in 'C1','C2','I') {
  $block = [regex]::Match($html, "const $name=``([^``]*)``").Groups[1].Value
  $i = 0
  foreach ($line in ($block.Trim() -split "`n")) {
    Save "$PSScriptRoot\audio\premium\$($name)_$i.wav" ($line.Split('|')[2])
    $i++
  }
}
$js = Get-Content "$PSScriptRoot\topik-premium.js" -Raw -Encoding UTF8
foreach ($m in [regex]::Matches($js, "\['(a\d+)','listening','([^']*)'")) {
  Save "$PSScriptRoot\audio\topic\$($m.Groups[1].Value).wav" $m.Groups[2].Value
}
$s.Dispose()
