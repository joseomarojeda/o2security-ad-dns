# Paso 3. Promoción a controlador de dominio

<sub>Paso 3 de 8 · [Índice](../README.md#pasos)</sub>

Con los roles instalados, el siguiente paso fue convertir el servidor en el primer controlador de dominio de un bosque nuevo llamado `O2SECURITY.COM`. Lo hice con el asistente que aparece en el Administrador del servidor al terminar la instalación de roles.

## Procedimiento en el asistente

1. En el Administrador del servidor, clic en la bandera de notificaciones > Promover este servidor a controlador de dominio.
2. Configuración de implementación: Agregar un nuevo bosque, con nombre de dominio raíz `O2SECURITY.COM`.
3. Opciones del controlador de dominio: dejar marcados Servidor DNS y Catálogo global, y escribir la contraseña del modo de restauración de servicios de directorio (DSRM). Esa contraseña se guarda aparte; sirve para recuperar AD si algún día no arranca.
4. Opciones de DNS: aparece un aviso de delegación que se puede ignorar, porque es un dominio nuevo sin zona padre.
5. Opciones adicionales: el asistente propone el NetBIOS `O2SECURITY`.
6. Rutas: se dejan las predeterminadas (base de datos, logs y SYSVOL en `C:\Windows`).
7. Revisión de requisitos previos e Instalar. El servidor se reinicia solo al terminar.

## Comando equivalente en PowerShell

```powershell
Install-ADDSForest -DomainName "O2SECURITY.COM" -DomainNetbiosName "O2SECURITY" `
  -InstallDns -ForestMode WinThreshold -DomainMode WinThreshold `
  -SafeModeAdministratorPassword (Read-Host -AsSecureString "Contraseña DSRM")
```

## Resultado

El dominio quedó así:

| Dato | Valor |
|---|---|
| Dominio | `o2security.com` |
| NetBIOS | `O2SECURITY` |
| Nivel funcional | `Windows2016Domain` |
| Controlador de dominio | `O2SECURITYDC01` |
| IP | `192.168.100.30` |
| Catálogo global | Sí |

El nivel funcional quedó en Windows Server 2016, que es lo que propone el asistente por defecto. Windows Server 2025 permite subirlo a 2025, pero para este laboratorio no hace falta y se puede elevar después si algún componente lo pide.

## Verificación

```powershell
Get-WindowsFeature -Name AD-Domain-Services, DNS
Get-ADDomain | Select-Object DNSRoot, NetBIOSName, DomainMode, PDCEmulator
Get-ADDomainController | Select-Object Name, Domain, IPv4Address, IsGlobalCatalog
```

<p align="center"><img src="../img/03-verificacion-dominio.png" width="820" alt="Roles instalados y dominio creado"><br><sub>Roles instalados y dominio creado</sub></p>
En la consola Usuarios y equipos de Active Directory aparece el dominio con sus contenedores predeterminados y el servidor dentro de Domain Controllers como catálogo global.

<p align="center"><img src="../img/03-consola-aduc.png" width="820" alt="Consola de Usuarios y equipos de Active Directory"><br><sub>Consola de Usuarios y equipos de Active Directory</sub></p>
En el Administrador del servidor los roles AD DS y DNS aparecen sin alertas.

<p align="center"><img src="../img/03-server-manager.png" width="820" alt="Panel del Administrador del servidor"><br><sub>Panel del Administrador del servidor</sub></p>

---

<sub>[← Instalación de los roles AD DS y DNS](02-instalacion-roles.md) · [Índice](../README.md#pasos) · [Configuración y verificación del DNS →](04-configuracion-dns.md)</sub>
