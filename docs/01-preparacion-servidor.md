# Paso 1. Preparación del servidor

<sub>Paso 1 de 8 · [Índice](../README.md#pasos)</sub>

> [!NOTE]
> En este paso salieron dos hallazgos: la hora desfasada del servidor ([#1](../HALLAZGOS.md#1-hora-incorrecta-después-de-configurar-la-zona-horaria)) y el nombre de más de 15 caracteres ([#2](../HALLAZGOS.md#2-nombre-del-servidor-demasiado-largo)).

Antes de instalar cualquier rol, el servidor necesita un nombre definitivo y una IP fija. Un controlador de dominio con IP por DHCP es mala idea: si la dirección cambia, los clientes dejan de encontrar el DNS y con eso se cae todo el dominio. El nombre también conviene dejarlo desde ahora, porque cambiarlo después de promover el servidor es más complicado.

## Configuración aplicada

| Parámetro | Valor |
|---|---|
| Nombre del equipo | `O2SECURITYDC01` |
| IP | `192.168.100.30/24` |
| Puerta de enlace | `192.168.100.1` |
| DNS temporal | `8.8.8.8` |
| Zona horaria | Central Standard Time (Mexico) |

El DNS de `8.8.8.8` es provisional. Lo dejo así para que el servidor pueda bajar actualizaciones mientras todavía no tiene su propio DNS. Después de la promoción lo apunto a sí mismo.

## Comandos utilizados

Todo se ejecuta en PowerShell como administrador.

Identificar el nombre de la tarjeta de red:

```powershell
Get-NetAdapter
```

Asignar la IP fija y el DNS temporal (en mi caso la tarjeta se llama `Ethernet0`; cambiarlo si la tarjeta tiene otro nombre):

```powershell
New-NetIPAddress -InterfaceAlias "Ethernet0" -IPAddress 192.168.100.30 -PrefixLength 24 -DefaultGateway 192.168.100.1
Set-DnsClientServerAddress -InterfaceAlias "Ethernet0" -ServerAddresses 8.8.8.8
```

Ajustar la zona horaria:

```powershell
Set-TimeZone -Id "Central Standard Time (Mexico)"
```

Cambiar el nombre del equipo y reiniciar:

```powershell
Rename-Computer -NewName "O2SECURITYDC01" -Restart
```

## Verificación

Después del reinicio:

```powershell
hostname
Get-NetIPConfiguration
```

`hostname` debe devolver `O2SECURITYDC01` y la configuración de red debe mostrar la IP `192.168.100.30` con su puerta de enlace.

<p align="center"><img src="../img/01-verificacion-red.png" width="820" alt="Verificación del paso 1"><br><sub>Verificación del paso 1</sub></p>
En esta captura el equipo todavía se llamaba `O2CIBERSECURITYDC01`. Después lo renombré a `O2SECURITYDC01` porque el primer nombre pasaba de 15 caracteres (ver hallazgo #2).

---

<sub>[← Inicio](../README.md) · [Índice](../README.md#pasos) · [Instalación de los roles AD DS y DNS →](02-instalacion-roles.md)</sub>
