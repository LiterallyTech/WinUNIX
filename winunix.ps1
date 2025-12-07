If (-Not ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltinRole]::Administrator)) {
    Start-Process powershell.exe -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    exit
}

$version = "1.0.0"
$installDir = "$env:WINDIR\System32\WinUNIX"
$cmds = @('touch','pwd','ls','mkdir','rm','cat','echo','cp','mv','grep','find','head','tail','chmod','chown','whoami','date','uname','clear','wc','rmdir','ln','basename','dirname','sort','df','du','ps','kill','top','wget','curl','tar','unzip','which','man','alias','history','export','env','printenv','sleep','yes','seq','tr','cut','paste','uniq','diff','comm','tee','xargs','less','more','awk','sed','file','stat','uptime','free','mount','umount','whereis','hostname','ping','ifconfig','netstat','ssh','scp','ftp','telnet','tree','winunix')

$hasFolder = Test-Path $installDir
$hasBats = $false
foreach ($c in $cmds) {
    if (Test-Path "$env:WINDIR\System32\$c.bat") {
        $hasBats = $true
        break
    }
}

if ($hasFolder -or $hasBats) {
    Write-Host "`nWinUNIX is already installed." -ForegroundColor Yellow
    Write-Host "`nWhat do you want to do?"
    Write-Host "  [1] Reinstall"
    Write-Host "  [2] Uninstall"
    Write-Host "  [3] Cancel"
    Write-Host ""
    $choice = Read-Host "Enter choice"
    
    if ($choice -eq "2") {
        Write-Host "`nUninstalling WinUNIX..." -ForegroundColor Cyan
        
        if (Test-Path $installDir) {
            Remove-Item $installDir -Recurse -Force -ErrorAction SilentlyContinue
        }
        
        $removed = 0
        foreach ($c in $cmds) {
            $bat = "$env:WINDIR\System32\$c.bat"
            if (Test-Path $bat) {
                Remove-Item $bat -Force -ErrorAction SilentlyContinue
                $removed++
            }
        }
        
        $path = [Environment]::GetEnvironmentVariable("Path", [EnvironmentVariableTarget]::Machine)
        if ($path -like "*$installDir*") {
            $newPath = ($path -split ';' | Where-Object { $_ -ne $installDir }) -join ';'
            [Environment]::SetEnvironmentVariable("Path", $newPath, [EnvironmentVariableTarget]::Machine)
        }
        
        Write-Host "`nUninstall complete! Removed $removed commands." -ForegroundColor Green
        Write-Host "Close and reopen CMD/PowerShell windows to apply changes.`n" -ForegroundColor Gray
        exit
    } elseif ($choice -eq "1") {
        Write-Host "`nCleaning old installation..." -ForegroundColor Cyan
        
        if (Test-Path $installDir) {
            Remove-Item $installDir -Recurse -Force -ErrorAction SilentlyContinue
        }
        
        foreach ($c in $cmds) {
            $bat = "$env:WINDIR\System32\$c.bat"
            if (Test-Path $bat) {
                Remove-Item $bat -Force -ErrorAction SilentlyContinue
            }
        }
        
        Write-Host "Cleaned. Starting fresh install...`n" -ForegroundColor Green
    } else {
        Write-Host "`nCancelled.`n" -ForegroundColor Gray
        exit
    }
}

Write-Host ""
Write-Host "======================================" -ForegroundColor Cyan
Write-Host "    WinUNIX Installer v$version" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Installing 74 UNIX commands for Windows..." -ForegroundColor White
Write-Host ""

if (-not (Test-Path $installDir)) {
    New-Item -ItemType Directory -Path $installDir | Out-Null
}

$installed = 0
foreach ($cmd in $cmds) {
    $ps1 = "$installDir\$cmd.ps1"
    $bat = "$env:WINDIR\System32\$cmd.bat"
    
    switch ($cmd) {
        'winunix' { Set-Content $ps1 "Write-Host 'WinUNIX v$version' -ForegroundColor Cyan; Write-Host 'UNIX commands for Windows' -ForegroundColor Gray; Write-Host 'by rwusmm' -ForegroundColor Gray" }
        'touch' { Set-Content $ps1 'param([string]$file); if(-not $file){Write-Host "Usage: touch filename"; exit}; if(Test-Path $file){(Get-Item $file).LastWriteTime = Get-Date}else{New-Item -ItemType File -Path $file -Force | Out-Null}' }
        'pwd' { Set-Content $ps1 'Get-Location | Select-Object -ExpandProperty Path' }
        'ls' { Set-Content $ps1 'param([string]$path="."); Get-ChildItem $path | Format-Table Mode,LastWriteTime,Length,Name -AutoSize' }
        'mkdir' { Set-Content $ps1 'param([string]$dir); if(-not $dir){Write-Host "Usage: mkdir directory"; exit}; New-Item -ItemType Directory -Path $dir -Force | Out-Null' }
        'rm' { Set-Content $ps1 'param([string]$file); if(-not $file){Write-Host "Usage: rm file"; exit}; Remove-Item -Path $file -Force -Recurse' }
        'cat' { Set-Content $ps1 'param([string]$file); if(-not $file){Write-Host "Usage: cat file"; exit}; Get-Content $file' }
        'echo' { Set-Content $ps1 'param([Parameter(ValueFromRemainingArguments=$true)]$args); Write-Output ($args -join " ")' }
        'cp' { Set-Content $ps1 'param([string]$source,[string]$dest); if(-not $source -or -not $dest){Write-Host "Usage: cp source dest"; exit}; Copy-Item -Path $source -Destination $dest -Force -Recurse' }
        'mv' { Set-Content $ps1 'param([string]$source,[string]$dest); if(-not $source -or -not $dest){Write-Host "Usage: mv source dest"; exit}; Move-Item -Path $source -Destination $dest -Force' }
        'grep' { Set-Content $ps1 'param([string]$pattern,[string]$file); if(-not $pattern){Write-Host "Usage: grep pattern [file]"; exit}; if($file){Select-String -Pattern $pattern -Path $file}else{$input | Select-String -Pattern $pattern}' }
        'find' { Set-Content $ps1 'param([string]$path=".",[string]$name); if($name){Get-ChildItem -Path $path -Recurse -Filter "*$name*" | Select-Object -ExpandProperty FullName}else{Get-ChildItem -Path $path -Recurse | Select-Object -ExpandProperty FullName}' }
        'head' { Set-Content $ps1 'param([string]$file,[int]$n=10); if(-not $file){Write-Host "Usage: head [-n lines] file"; exit}; Get-Content $file -TotalCount $n' }
        'tail' { Set-Content $ps1 'param([string]$file,[int]$n=10); if(-not $file){Write-Host "Usage: tail [-n lines] file"; exit}; Get-Content $file -Tail $n' }
        'chmod' { Set-Content $ps1 'param([string]$mode,[string]$file); Write-Host "chmod: Windows simulation - $mode $file"' }
        'chown' { Set-Content $ps1 'param([string]$owner,[string]$file); Write-Host "chown: Windows simulation - $owner $file"' }
        'whoami' { Set-Content $ps1 '[Environment]::UserDomainName + "\" + [Environment]::UserName' }
        'date' { Set-Content $ps1 'Get-Date -Format "ddd MMM dd HH:mm:ss yyyy"' }
        'uname' { Set-Content $ps1 'param([string]$a); if($a -eq "-a"){"Windows NT $env:COMPUTERNAME"}else{"Windows NT"}' }
        'clear' { Set-Content $ps1 'Clear-Host' }
        'wc' { Set-Content $ps1 'param([string]$file); if(-not $file){Write-Host "Usage: wc file"; exit}; $c=Get-Content $file; Write-Output "$($c.Count) $((($c -join " ") -split "\s+").Count) $(($c -join "`n").Length) $file"' }
        'rmdir' { Set-Content $ps1 'param([string]$dir); if(-not $dir){Write-Host "Usage: rmdir directory"; exit}; Remove-Item -Path $dir -Recurse -Force' }
        'ln' { Set-Content $ps1 'param([string]$target,[string]$link); if(-not $target -or -not $link){Write-Host "Usage: ln target link"; exit}; New-Item -ItemType SymbolicLink -Path $link -Target $target -Force | Out-Null' }
        'basename' { Set-Content $ps1 'param([string]$path); if(-not $path){Write-Host "Usage: basename path"; exit}; Split-Path $path -Leaf' }
        'dirname' { Set-Content $ps1 'param([string]$path); if(-not $path){Write-Host "Usage: dirname path"; exit}; Split-Path $path -Parent' }
        'sort' { Set-Content $ps1 'param([string]$file); if($file){Get-Content $file | Sort-Object}else{$input | Sort-Object}' }
        'df' { Set-Content $ps1 'Get-PSDrive -PSProvider FileSystem | Format-Table Name,@{Label="Used(GB)";Expression={[math]::Round($_.Used/1GB,2)}},@{Label="Free(GB)";Expression={[math]::Round($_.Free/1GB,2)}},Root -AutoSize' }
        'du' { Set-Content $ps1 'param([string]$path="."); Get-ChildItem -Path $path -Recurse -File | Measure-Object -Property Length -Sum | Select-Object @{Name="Size(MB)";Expression={[math]::Round($_.Sum/1MB,2)}},Count' }
        'ps' { Set-Content $ps1 'Get-Process | Format-Table Id,ProcessName,CPU,@{Label="Mem(MB)";Expression={[math]::Round($_.WorkingSet/1MB,2)}} -AutoSize' }
        'kill' { Set-Content $ps1 'param([int]$id); if(-not $id){Write-Host "Usage: kill process_id"; exit}; Stop-Process -Id $id -Force' }
        'top' { Set-Content $ps1 'Get-Process | Sort-Object CPU -Descending | Select-Object -First 20 | Format-Table Id,ProcessName,CPU,@{Label="Mem(MB)";Expression={[math]::Round($_.WorkingSet/1MB,2)}} -AutoSize' }
        'wget' { Set-Content $ps1 'param([string]$url,[string]$out); if(-not $url){Write-Host "Usage: wget url [-out filename]"; exit}; if($out){Invoke-WebRequest -Uri $url -OutFile $out}else{Invoke-WebRequest -Uri $url}' }
        'curl' { Set-Content $ps1 'param([string]$url); if(-not $url){Write-Host "Usage: curl url"; exit}; (Invoke-WebRequest -Uri $url).Content' }
        'tar' { Set-Content $ps1 'param([string]$args); Write-Host "tar: Use Compress-Archive or tar.exe"' }
        'unzip' { Set-Content $ps1 'param([string]$file,[string]$dest="."); if(-not $file){Write-Host "Usage: unzip file [dest]"; exit}; Expand-Archive -Path $file -DestinationPath $dest -Force' }
        'which' { Set-Content $ps1 'param([string]$cmd); if(-not $cmd){Write-Host "Usage: which command"; exit}; (Get-Command $cmd -ErrorAction SilentlyContinue).Source' }
        'man' { Set-Content $ps1 'param([string]$cmd); if(-not $cmd){Write-Host "Usage: man command"; exit}; Get-Help $cmd -Full' }
        'alias' { Set-Content $ps1 'Get-Alias | Format-Table Name,Definition -AutoSize' }
        'history' { Set-Content $ps1 'Get-History | Format-Table Id,CommandLine' }
        'export' { Set-Content $ps1 'param([string]$var); Write-Host "export: Use $env:VAR=value"' }
        'env' { Set-Content $ps1 'Get-ChildItem Env: | Format-Table Name,Value -AutoSize' }
        'printenv' { Set-Content $ps1 'param([string]$var); if($var){[Environment]::GetEnvironmentVariable($var)}else{Get-ChildItem Env: | Format-Table Name,Value -AutoSize}' }
        'sleep' { Set-Content $ps1 'param([int]$seconds=1); Start-Sleep -Seconds $seconds' }
        'yes' { Set-Content $ps1 'param([string]$str="y"); while($true){Write-Output $str}' }
        'seq' { Set-Content $ps1 'param([int]$start=1,[int]$end); if(-not $end){$end=$start; $start=1}; $start..$end' }
        'tr' { Set-Content $ps1 'param([string]$set1,[string]$set2); $input | ForEach-Object{$_ -replace $set1,$set2}' }
        'cut' { Set-Content $ps1 'param([string]$d="`t",[string]$f); if(-not $f){Write-Host "Usage: cut -d delim -f fields"; exit}; $input | ForEach-Object{($_ -split $d)[$f.Split(",") | ForEach-Object{[int]$_-1}] -join $d}' }
        'paste' { Set-Content $ps1 'param([string[]]$files); if(-not $files){Write-Host "Usage: paste file1 file2"; exit}; $content=@(); foreach($f in $files){$content+=(Get-Content $f)}; 0..($content[0].Count-1) | ForEach-Object{$i=$_; ($content | ForEach-Object{$_[$i]}) -join "`t"}' }
        'uniq' { Set-Content $ps1 '$input | Select-Object -Unique' }
        'diff' { Set-Content $ps1 'param([string]$file1,[string]$file2); if(-not $file1 -or -not $file2){Write-Host "Usage: diff file1 file2"; exit}; Compare-Object (Get-Content $file1) (Get-Content $file2)' }
        'comm' { Set-Content $ps1 'param([string]$file1,[string]$file2); if(-not $file1 -or -not $file2){Write-Host "Usage: comm file1 file2"; exit}; Compare-Object (Get-Content $file1) (Get-Content $file2) -IncludeEqual' }
        'tee' { Set-Content $ps1 'param([string]$file); if(-not $file){Write-Host "Usage: cmd | tee file"; exit}; $input | Tee-Object -FilePath $file' }
        'xargs' { Set-Content $ps1 'param([string]$cmd); if(-not $cmd){Write-Host "Usage: cmd | xargs cmd"; exit}; $input | ForEach-Object{Invoke-Expression "$cmd $_"}' }
        'less' { Set-Content $ps1 'param([string]$file); if(-not $file){Write-Host "Usage: less file"; exit}; Get-Content $file | Out-Host -Paging' }
        'more' { Set-Content $ps1 'param([string]$file); if(-not $file){Write-Host "Usage: more file"; exit}; Get-Content $file | Out-Host -Paging' }
        'awk' { Set-Content $ps1 'Write-Host "awk: Use Where-Object for filtering"' }
        'sed' { Set-Content $ps1 'Write-Host "sed: Use -replace operator"' }
        'file' { Set-Content $ps1 'param([string]$path); if(-not $path){Write-Host "Usage: file path"; exit}; $item=Get-Item $path; if($item.PSIsContainer){"directory"}else{$item.Extension}' }
        'stat' { Set-Content $ps1 'param([string]$path); if(-not $path){Write-Host "Usage: stat path"; exit}; Get-Item $path | Format-List *' }
        'uptime' { Set-Content $ps1 '$os=Get-CimInstance Win32_OperatingSystem; $uptime=(Get-Date)-$os.LastBootUpTime; "up $($uptime.Days)d $($uptime.Hours)h $($uptime.Minutes)m"' }
        'free' { Set-Content $ps1 '$os=Get-CimInstance Win32_OperatingSystem; "Total: $([math]::Round($os.TotalVisibleMemorySize/1MB,2))GB Free: $([math]::Round($os.FreePhysicalMemory/1MB,2))GB"' }
        'mount' { Set-Content $ps1 'Get-PSDrive -PSProvider FileSystem | Format-Table Name,Root,Description -AutoSize' }
        'umount' { Set-Content $ps1 'Write-Host "umount: Use Remove-PSDrive"' }
        'whereis' { Set-Content $ps1 'param([string]$cmd); if(-not $cmd){Write-Host "Usage: whereis cmd"; exit}; (Get-Command $cmd -ErrorAction SilentlyContinue).Source' }
        'hostname' { Set-Content $ps1 '$env:COMPUTERNAME' }
        'ping' { Set-Content $ps1 'param([string]$host); if(-not $host){Write-Host "Usage: ping host"; exit}; Test-Connection -ComputerName $host -Count 4' }
        'ifconfig' { Set-Content $ps1 'Get-NetIPConfiguration | Format-List' }
        'netstat' { Set-Content $ps1 'Get-NetTCPConnection | Format-Table LocalAddress,LocalPort,RemoteAddress,RemotePort,State -AutoSize' }
        'ssh' { Set-Content $ps1 'param([Parameter(ValueFromRemainingArguments=$true)]$args); ssh.exe $args' }
        'scp' { Set-Content $ps1 'param([Parameter(ValueFromRemainingArguments=$true)]$args); scp.exe $args' }
        'ftp' { Set-Content $ps1 'Write-Host "ftp: Use ftp.exe or Invoke-WebRequest"' }
        'telnet' { Set-Content $ps1 'Write-Host "telnet: Use Test-NetConnection -Port"' }
        'tree' { Set-Content $ps1 'param([string]$path="."); tree.com $path' }
    }
    
    Set-Content $bat "@echo off`npowershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$ps1`" %*"
    $installed++
    Write-Host "  [+] $cmd" -ForegroundColor Green
}

$path = [Environment]::GetEnvironmentVariable("Path", [EnvironmentVariableTarget]::Machine)
if (-not ($path -like "*$installDir*")) {
    [Environment]::SetEnvironmentVariable("Path", "$path;$installDir", [EnvironmentVariableTarget]::Machine)
}

Write-Host ""
Write-Host "Installation complete! Installed $installed commands." -ForegroundColor Green
Write-Host ""
Write-Host "Restart your CMD/PowerShell windows to use the commands." -ForegroundColor Yellow
Write-Host "Type 'winunix' to check version." -ForegroundColor Cyan
Write-Host ""