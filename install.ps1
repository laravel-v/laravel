param([string]$Name = "")

if ([string]::IsNullOrWhiteSpace($Name)) {
    Write-Host 'usage: $s = (Invoke-WebRequest https://raw.githubusercontent.com/laravel-v/laravel/main/install.ps1).Content; & ([scriptblock]::Create($s)) my-app'
    exit 1
}

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Host 'git is required to create a new Laravel V project.'
    exit 1
}

if (Test-Path $Name) {
    Write-Host "destination '$Name' already exists"
    exit 1
}

git clone --depth 1 https://github.com/laravel-v/laravel.git $Name
Remove-Item -Recurse -Force "$Name\.git" -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force "$Name\site" -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force "$Name\storage" -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force "$Name\resources" -ErrorAction SilentlyContinue
Get-ChildItem $Name -Filter "*.exe" | Remove-Item -Force -ErrorAction SilentlyContinue
Get-ChildItem $Name -Filter "*.manifest" | Remove-Item -Force -ErrorAction SilentlyContinue
$vmod = Get-Content "$Name\v.mod" -Raw
$vmod = $vmod.Replace("name: 'laravel_v'", "name: '$Name'")
Set-Content "$Name\v.mod" $vmod
Write-Host "Created Laravel V project in $Name"
Write-Host "Next: cd $Name; v test tests/; v run ."
