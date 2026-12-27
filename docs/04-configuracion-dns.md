# Paso 4. Configuración y verificación del DNS

<sub>Paso 4 de 8 · [Índice](../README.md#pasos)</sub>

> [!TIP]
> Antes de publicar capturas de DNS revisa que no aparezca una IPv6 global de tu conexión. Ver [hallazgo #3](../HALLAZGOS.md#3-cuidar-qué-datos-salen-en-las-capturas).

## Zonas creadas

Al promover el servidor, el asistente creó la zona de búsqueda directa `o2security.com` integrada en Active Directory, con los registros SRV (`_msdcs`, `_sites`, `_tcp`, `_udp`) que usan los equipos para encontrar el controlador de dominio. También quedó la zona inversa `100.168.192.in-addr.arpa` para la red `192.168.100.0/24`.

<p align="center"><img src="../img/04-zonas-dns.png" width="820" alt="Zonas DNS"><br><sub>Zonas DNS</sub></p>
## Reenviadores (forwarders)

El DNS del dominio responde por la zona `O2SECURITY.COM`. Cuando un equipo pregunta por un nombre de internet, el servidor reenvía la consulta a los reenviadores. Puse cuatro DNS públicos de proveedores distintos, así si uno deja de contestar el servidor pasa al siguiente.

| Orden | IP | Proveedor |
|---|---|---|
| 1 | `1.0.0.1` | Cloudflare |
| 2 | `8.8.8.8` | Google |
| 3 | `9.9.9.9` | Quad9 |
| 4 | `208.67.222.222` | OpenDNS (Cisco) |

La opción "Usar sugerencias de raíz si no hay reenviadores disponibles" quedó activada como último recurso.

Si la red del laboratorio bloquea la salida directa a DNS públicos, la alternativa es usar la puerta de enlace `192.168.100.1` como reenviador.

### Procedimiento en la consola DNS

1. Abrir Administrador de DNS (Herramientas > DNS en el Administrador del servidor).
2. Clic derecho sobre el nombre del servidor > Propiedades.
3. Pestaña Reenviadores > Editar.
4. Escribir cada IP y dar Enter. Cada IP debe validarse con su nombre y una palomita.
5. Aceptar y Aplicar.

<p align="center"><img src="../img/04-reenviadores.png" width="820" alt="Reenviadores configurados"><br><sub>Reenviadores configurados</sub></p>
### Comando equivalente en PowerShell

```powershell
Set-DnsServerForwarder -IPAddress 1.0.0.1, 8.8.8.8, 9.9.9.9, 208.67.222.222
```

### Verificación

```powershell
Get-DnsServerForwarder
Resolve-DnsName www.microsoft.com -Server 127.0.0.1
```

## DNS del propio servidor

Después de la promoción, la tarjeta `Ethernet0` quedó apuntando a la IP del mismo servidor (`192.168.100.30`) en lugar del `8.8.8.8` temporal del paso 1. Así el DC resuelve contra su propia zona y la salida a internet pasa por los reenviadores.

```powershell
Get-DnsClientServerAddress -InterfaceAlias "Ethernet0" -AddressFamily IPv4
```

<p align="center"><img src="../img/04-dns-cliente.png" width="820" alt="DNS de la tarjeta de red"><br><sub>DNS de la tarjeta de red</sub></p>
## Pruebas de resolución

Para dar por terminado el DNS probé cuatro cosas: que el dominio resuelva a la IP del DC, que exista el registro SRV con el que los equipos encuentran el controlador de dominio, que salga a internet por los reenviadores y que la zona inversa responda.

```powershell
Resolve-DnsName o2security.com -Type A
Resolve-DnsName _ldap._tcp.dc._msdcs.o2security.com -Type SRV
Resolve-DnsName www.microsoft.com
Resolve-DnsName 192.168.100.30
```

| Prueba | Resultado |
|---|---|
| Dominio | `o2security.com` resuelve a `192.168.100.30` |
| Registro SRV de LDAP | Apunta a `o2securitydc01.o2security.com`, puerto 389 |
| Nombre externo | `www.microsoft.com` resuelve a través de Akamai, así que los reenviadores funcionan |
| Zona inversa | `192.168.100.30` devuelve el PTR `O2SECURITYDC01.o2security.com` |

Las IPv6 que aparecen en la consulta de `www.microsoft.com` (`2600:1404:...`) son de la red de Akamai, no de mi conexión. La consulta del dominio solo devolvió IPv4, así que el DC no tiene registrada ninguna IPv6 global (ver hallazgo #3).

<p align="center"><img src="../img/04-pruebas-resolucion.png" width="820" alt="Pruebas de resolución"><br><sub>Pruebas de resolución</sub></p>
<p align="center"><img src="../img/04-resolucion-ipv4.png" width="820" alt="Resolución del dominio solo IPv4"><br><sub>Resolución del dominio solo IPv4</sub></p>

---

<sub>[← Promoción a controlador de dominio](03-promocion-dc.md) · [Índice](../README.md#pasos) · [Unidad organizativa IDIRA →](05-ou-idira.md)</sub>
