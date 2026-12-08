param(
    [Parameter(Mandatory = $true)][string]$Ipa
)

Set-Location "C:\Users\Shadow\Documents\Default Project\larp-revolut"

$tag = "v1.0"
$notes = @"
Revolut LARP — polska wersja offline (PLN).

- brak logowania i rejestracji, brak sieci
- czarna karta z prawdziwym logo Revolut / Visa / contactless
- potrójne dotknięcie salda otwiera panel LARP (saldo, waluta, transakcje)
- interfejs PL, waluta PLN

Instalacja: podpisz w ksign (IPA jest unsigned).
"@

$existing = gh release view $tag --json tagName 2>$null
if ($LASTEXITCODE -eq 0) {
    gh release upload $tag $Ipa --clobber
} else {
    gh release create $tag $Ipa --title "Revolut LARP 1.0 (PLN)" --notes $notes
}

$url = "https://github.com/sonekkdev/larp-revolut/releases/download/$tag/Revolut-LARP.ipa"
$short = Invoke-RestMethod ("https://tinyurl.com/api-create.php?url=" + [uri]::EscapeDataString($url))

Write-Output "URL: $url"
Write-Output "SHORT: $short"
