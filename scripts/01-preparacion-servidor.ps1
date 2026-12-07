# Paso 1. Preparación del servidor O2SECURITYDC01
# Ejecutar en PowerShell como administrador.

Get-NetAdapter

New-NetIPAddress -InterfaceAlias "Ethernet0" -IPAddress 192.168.100.30 -PrefixLength 24 -DefaultGateway 192.168.100.1
Set-DnsClientServerAddress -InterfaceAlias "Ethernet0" -ServerAddresses 8.8.8.8

Set-TimeZone -Id "Central Standard Time (Mexico)"

Rename-Computer -NewName "O2SECURITYDC01" -Restart

# Verificación (después del reinicio)
# hostname
# Get-NetIPConfiguration
