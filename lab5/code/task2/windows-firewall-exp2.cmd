@echo off
rem ????? VirtualBox ????????
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server" /v fDenyTSConnections /t REG_DWORD /d 0 /f
sc config TermService start= demand
sc start TermService
netsh advfirewall firewall add rule name="Exp2-RDP-allow" dir=in action=allow protocol=TCP localport=3389 profile=any
netsh advfirewall firewall add rule name="Exp2-block-3389" dir=in action=block protocol=TCP localport=3389 profile=any
netsh advfirewall firewall add rule name="Exp2-block-IE" dir=out action=block program="C:\Program Files\Internet Explorer\iexplore.exe" enable=yes profile=any
netsh advfirewall firewall show rule name="Exp2-block-3389" verbose
netsh advfirewall firewall show rule name="Exp2-block-IE" verbosenetsh advfirewall firewall add rule name=Exp2-block-IE-x86 dir=out action=block program="C:\Program Files (x86)\Internet Explorer\iexplore.exe" enable=yes profile=any
