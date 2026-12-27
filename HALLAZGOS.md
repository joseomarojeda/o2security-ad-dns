# Hallazgos y dificultades

<sub>[← Volver al índice](README.md#hallazgos)</sub>

Aquí voy anotando lo que no salió a la primera, qué lo causó y cómo lo resolví.

| # | Paso | Qué pasó | Causa | Solución |
|---|---|---|---|---|
| 1 | Paso 1 | Después de aplicar `Set-TimeZone` el servidor marcaba las 5:28 a. m. cuando en Ciudad de México eran las 9:28 p. m. | La zona horaria quedó bien, el problema era el reloj del sistema, que traía la hora desfasada desde la instalación. | Intenté sincronizar con `time.windows.com` sin éxito; la corregí a mano con `Set-Date` (ver detalle abajo). |
| 2 | Paso 1 | El nombre que puse al servidor, `O2CIBERSECURITYDC01`, tenía 19 caracteres. | Windows limita el nombre NetBIOS de un equipo a 15 caracteres y recorta lo que sobra. | Lo cambié a `O2SECURITYDC01` (14 caracteres) antes de promoverlo a controlador de dominio. |
| 3 | Paso 4 | Antes de publicar capturas revisé si las pruebas de DNS exponían datos de mi red. | Las IPs privadas `192.168.100.x` no son un riesgo, pero si el DC toma una IPv6 global del módem, la registra en el DNS y aparece al resolver el dominio. | Usar `Resolve-DnsName o2security.com -Type A` y tapar cualquier IPv6 global en las capturas. |
| 4 | Paso 5 | Al verificar las OU, la columna `ProtectedFromAccidentalDeletion` salió vacía. | `Get-ADOrganizationalUnit` solo trae un grupo básico de propiedades; las demás hay que pedirlas con `-Properties`. | Repetir la consulta con `-Properties ProtectedFromAccidentalDeletion`. |

## 1. Hora incorrecta después de configurar la zona horaria

Apliqué `Set-TimeZone -Id "Central Standard Time (Mexico)"` y el comando no marcó error, pero el reloj seguía mostrando una hora que no correspondía. Con `Get-TimeZone` confirmé que la zona sí estaba aplicada, así que el desfase venía del reloj del sistema y no de la zona.

En un dominio esto no es un detalle menor. Kerberos rechaza la autenticación cuando la diferencia de hora entre el cliente y el controlador de dominio pasa de 5 minutos, y como el DC va a ser la fuente de hora de todo el dominio, tiene que arrancar con la hora correcta.

Lo resolví sincronizando contra un servidor NTP público:

```powershell
w32tm /config /manualpeerlist:"time.windows.com,0x8" /syncfromflags:manual /reliable:yes /update
Restart-Service w32time
w32tm /resync /force
```

El primer intento no funcionó. `w32tm /resync /force` respondió "The computer did not resync because no time data was available" y `w32tm /query /status` mostraba como fuente `Local CMOS Clock`, es decir, el servidor seguía tomando la hora de su propio reloj. El reloj iba 8 horas adelantado (marcaba viernes 5:30 a. m. cuando eran las 9:30 p. m. del jueves).

Para saber si el servidor alcanzaba el NTP probé la conexión directa:

```powershell
w32tm /stripchart /computer:time.windows.com /samples:3 /dataonly
```

Como la sincronización no funcionó, la ajusté a mano:

```powershell
Set-Date -Date "2026-12-03 21:35"
```

Después de eso `Get-Date` ya mostraba la hora correcta (jueves 3 de diciembre de 2026, 9:36 p. m.), como se ve en la captura del paso 1.

Queda pendiente: la hora manual se va desfasando con los días. Cuando el servidor ya sea controlador de dominio hay que revisar por qué no llega a `time.windows.com` (salida a internet o UDP 123) y dejarlo sincronizando con una fuente NTP externa, porque todos los equipos del dominio van a tomar la hora de él.

## 2. Nombre del servidor demasiado largo

El primer nombre que le di al servidor fue `O2CIBERSECURITYDC01`. Windows lo aceptó, pero el nombre NetBIOS solo admite 15 caracteres, así que internamente quedaba recortado como `O2CIBERSECURITY`. En un controlador de dominio eso genera confusión en logs, en registros DNS y más adelante en el PAM, donde el servidor se identifica por nombre.

Lo renombré a `O2SECURITYDC01` antes de la promoción. Hacerlo en ese momento solo costó un reinicio; después de promover el servidor, renombrar un DC es un proceso de varios pasos con `netdom computername`.

## 3. Cuidar qué datos salen en las capturas

Como este repositorio va a ser público, antes de tomar las capturas de las pruebas de DNS revisé qué datos podían quedar expuestos. `Resolve-DnsName www.microsoft.com` solo devuelve IPs de Microsoft, que son públicas, y no muestra desde qué IP sale mi red. Las direcciones `192.168.100.x` son privadas (RFC 1918) y no se alcanzan desde internet.

El caso que sí hay que cuidar es IPv6. Si la tarjeta del servidor recibe una dirección global de mi proveedor (las que empiezan con `2` o `3`), el controlador de dominio la registra en su zona y aparece al resolver `o2security.com`. Esa dirección identifica la conexión. Para evitarlo limité la consulta a IPv4 con `-Type A` y revisé cada captura antes de agregarla.

## 4. Columna de protección vacía al verificar las OU

Creé las tres OU con `-ProtectedFromAccidentalDeletion $true` y, al listarlas con `Get-ADOrganizationalUnit ... | Select-Object Name, DistinguishedName, ProtectedFromAccidentalDeletion`, la última columna salió en blanco. Al principio parecía que la protección no se había aplicado.

No era eso. Los cmdlets del módulo de Active Directory solo devuelven por defecto unas cuantas propiedades, y `Select-Object` no puede mostrar algo que nunca se pidió al servidor. Hay que agregar `-Properties` con el atributo que se quiere ver:

```powershell
Get-ADOrganizationalUnit -SearchBase "OU=IDIRA,DC=o2security,DC=com" -Filter * -Properties ProtectedFromAccidentalDeletion |
  Select-Object Name, DistinguishedName, ProtectedFromAccidentalDeletion
```

Lo mismo pasa con `Get-ADUser` y `Get-ADComputer`, así que lo tomé en cuenta para los siguientes pasos.
