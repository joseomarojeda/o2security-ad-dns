# Paso 2. Instalación de los roles AD DS y DNS
# Equivalente en PowerShell de lo que se hizo en el Administrador del servidor.

Install-WindowsFeature -Name AD-Domain-Services, DNS -IncludeManagementTools

# Verificación
Get-WindowsFeature -Name AD-Domain-Services, DNS
