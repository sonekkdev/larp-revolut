param(
    [Parameter(Mandatory = $true)][string]$RunId,
    [Parameter(Mandatory = $true)][string]$Out
)

Set-Location "C:\Users\Shadow\Documents\Default Project\larp-revolut"

gh run watch $RunId --interval 15 --exit-status

if ($LASTEXITCODE -ne 0) {
    Write-Output "RUN FAILED"
    gh run view $RunId --log-failed 2>&1 | Select-Object -Last 80
    exit 1
}

New-Item -ItemType Directory -Force -Path $Out | Out-Null
gh run download $RunId -n screenshots -D $Out
gh run download $RunId -n Revolut-LARP -D $Out
Get-ChildItem $Out | Select-Object Name, Length | Format-Table -AutoSize
