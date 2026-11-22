$env:OPENCODE_ENABLE_EXA = 'true'

# opencode completion emits bash only; yargs completions track the installed version
Register-ArgumentCompleter -Native -CommandName opencode -ScriptBlock {
    param($wordToComplete, $commandAst, $cursorPosition)

    $tokens = @($commandAst.CommandElements | ForEach-Object { $_.Extent.Text })
    if ($tokens[-1] -ne $wordToComplete) { $tokens += $wordToComplete }

    & opencode --get-yargs-completions @tokens |
        Where-Object { $_ -ne '$0' -and $_.StartsWith($wordToComplete, [System.StringComparison]::OrdinalIgnoreCase) } |
        ForEach-Object {
            $type = if ($_ -like '-*') { 'ParameterName' } else { 'ParameterValue' }
            [System.Management.Automation.CompletionResult]::new($_, $_, $type, $_)
        }
}
