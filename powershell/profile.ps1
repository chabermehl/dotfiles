Write-Host "Loading profile..."
if ($host.Name -eq 'ConsoleHost') {
    Write-Host "Importing: PSReadLine"
    Import-Module PSReadLine
}

# $env:POSH_GIT_ENABLED = $true
Write-Host "Importing: terminal-icons"
Import-Module -Name Terminal-Icons
Write-Host "Importing: gsudo"
Import-Module 'C:\Program Files\gsudo\Current\gsudoModule.psd1'

Write-Host "Initializing: oh-my-posh (v29.0.2)"
# (@(& 'C:/Users/Jacob/AppData/Local/Programs/oh-my-posh/bin/oh-my-posh.exe' init pwsh --config='C:\terminal\prompt\hanselman.json' --print) -join "`n") | Invoke-Expression
# & ([ScriptBlock]::Create((oh-my-posh init pwsh --config "C:\dotfiles\pixel-robots.omp.json" --print) -join "`n"))
oh-my-posh init pwsh --config "C:\dotfiles\oh-my-posh\tokyo.omp.json" | Invoke-Expression

# Write-Host "Importing WSL commands..."
# Import-WslCommand "awk", "find", "grep", "head", "less", "man", "sed", "seq", "ssh", "tail", "touch"

Write-Host "Initializing: AutoCompletion (general)"
Register-ArgumentCompleter -Native -CommandName winget -ScriptBlock {
    param($wordToComplete, $commandAst, $cursorPosition)
    [Console]::InputEncoding = [Console]::OutputEncoding = $OutputEncoding = [System.Text.Utf8Encoding]::new()
    $Local:word = $wordToComplete.Replace('"', '""')
    $Local:ast = $commandAst.ToString().Replace('"', '""')
    winget complete --word="$Local:word" --commandline "$Local:ast" --position $cursorPosition | ForEach-Object {
        [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_)
    }
}

Write-Host "Initializing: AutoCompletion (dotnet)"
# PowerShell parameter completion shim for the dotnet CLI
Register-ArgumentCompleter -Native -CommandName dotnet -ScriptBlock {    
    param($commandName, $wordToComplete, $cursorPosition)
    dotnet complete --position $cursorPosition "$wordToComplete" | ForEach-Object {
        [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_)    
    }
}

# This is an example profile for PSReadLine.
#
# This is roughly what I use so there is some emphasis on emacs bindings,
# but most of these bindings make sense in Windows mode as well.
# Searching for commands with up/down arrow is really handy.  The
# option "moves to end" is useful if you want the cursor at the end
# of the line while cycling through history like it does w/o searching,
# without that option, the cursor will remain at the position it was
# when you used up arrow, which can be useful if you forget the exact
# string you started the search on.
Write-Host "Initializing: PSReadLine"
Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward

# `ForwardChar` accepts the entire suggestion text when the cursor is at the end of the line.
# This custom binding makes `RightArrow` behave similarly - accepting the next word instead of the entire suggestion text.
Set-PSReadLineKeyHandler -Key RightArrow `    -BriefDescription ForwardCharAndAcceptNextSuggestionWord `    -LongDescription "Move cursor one character to the right in the current editing line and accept the next word in suggestion when it's at the end of current editing line" `    -ScriptBlock {    
    param($key, $arg)
    $line = $null
    $cursor = $null    
    [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState([ref]$line, [ref]$cursor)    
    if ($cursor -lt $line.Length) {        
        [Microsoft.PowerShell.PSConsoleReadLine]::ForwardChar($key, $arg)    
    }
    else {
        [Microsoft.PowerShell.PSConsoleReadLine]::AcceptNextSuggestionWord($key, $arg)    
    }
}

Set-PSReadLineOption -PredictionSource History
Set-PSReadLineOption -PredictionViewStyle ListView
Set-PSReadLineOption -EditMode Windows

Write-Host "Importing: posh-git"
Import-Module posh-git
Write-Host "Importing: z"
Import-Module z