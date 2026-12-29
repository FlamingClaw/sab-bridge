param([string]$File, [string]$Pssa)
Import-Module "$Pssa/PSScriptAnalyzer.psd1"
$prof = @('win-48_x64_10.0.17763.0_5.1.17763.316_x64_4.0.30319.42000_framework')
$settings = @{ Rules = @{
  PSUseCompatibleSyntax = @{ Enable = $true; TargetVersions = @('5.1') }
  PSUseCompatibleCommands = @{ Enable = $true; TargetProfiles = $prof }
  PSUseCompatibleTypes = @{ Enable = $true; TargetProfiles = $prof } } }
$text = [IO.File]::ReadAllText($File)
$err = $null; $tok = $null
$null = [Management.Automation.Language.Parser]::ParseInput($text, [ref]$tok, [ref]$err)
"parse errors: $($err.Count)"; $err | ForEach-Object { $_.ToString() }
$r = @(Invoke-ScriptAnalyzer -ScriptDefinition $text -Settings $settings) + @(Invoke-ScriptAnalyzer -ScriptDefinition $text)
$r | Group-Object RuleName | ForEach-Object { "$($_.Count) $($_.Name)" }
$r | Where-Object { $_.RuleName -like '*Compat*' -or $_.Severity -ne 'Information' } | ForEach-Object { "$($_.Line) $($_.RuleName): $($_.Message)" } | Select-Object -Unique
