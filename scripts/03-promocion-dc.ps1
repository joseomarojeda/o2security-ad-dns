# Paso 3. Promoción a controlador de dominio (equivalente del asistente gráfico)

Install-ADDSForest -DomainName "O2SECURITY.COM" -DomainNetbiosName "O2SECURITY" `
  -InstallDns -ForestMode WinThreshold -DomainMode WinThreshold `
  -SafeModeAdministratorPassword (Read-Host -AsSecureString "Contraseña DSRM")

# Verificación
Get-ADDomain | Select-Object DNSRoot, NetBIOSName, DomainMode, PDCEmulator
Get-ADDomainController | Select-Object Name, Domain, IPv4Address, IsGlobalCatalog
