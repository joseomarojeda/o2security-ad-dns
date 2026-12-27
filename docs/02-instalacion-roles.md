# Paso 2. Instalación de los roles AD DS y DNS

<sub>Paso 2 de 8 · [Índice](../README.md#pasos)</sub>

En este paso solo se instalan los binarios de Active Directory Domain Services (AD DS) y del servidor DNS. El servidor todavía no es controlador de dominio; eso pasa en el paso 3, cuando se crea el bosque `O2SECURITY.COM`.

Instalo los dos roles juntos porque el DNS va integrado con Active Directory: las zonas del dominio se guardan dentro de AD y se replican con él. Lo hice desde la interfaz gráfica y abajo dejo el comando equivalente en PowerShell.

## Procedimiento en el Administrador del servidor

1. Abrir el Administrador del servidor (Server Manager).
2. Ir a Administrar > Agregar roles y características.
3. En "Antes de comenzar", dar clic en Siguiente.
4. Tipo de instalación: Instalación basada en características o en roles.
5. Selección de servidor: elegir este servidor (IP `192.168.100.30`).
6. Roles de servidor: marcar Servicios de dominio de Active Directory. Aparece una ventana para agregar las herramientas de administración; se acepta con Agregar características.
7. En la misma lista marcar Servidor DNS y aceptar igual sus herramientas. Si sale una advertencia de IP estática, no aplica porque ya se configuró en el paso 1.
8. Características: dejar lo que viene seleccionado y dar Siguiente.
9. Pasar las pantallas informativas de AD DS y de Servidor DNS con Siguiente.
10. Confirmación: marcar Reiniciar automáticamente el servidor de destino si es necesario y dar clic en Instalar.
11. Esperar a que termine. Al final aparece el enlace "Promover este servidor a controlador de dominio", que se usa en el paso 3.


## Comando equivalente en PowerShell

```powershell
Install-WindowsFeature -Name AD-Domain-Services, DNS -IncludeManagementTools
```

## Verificación

```powershell
Get-WindowsFeature -Name AD-Domain-Services, DNS
```

Los dos roles deben aparecer con `[X]` y en estado `Installed`. La salida está en la primera captura del paso 3.

---

<sub>[← Preparación del servidor](01-preparacion-servidor.md) · [Índice](../README.md#pasos) · [Promoción a controlador de dominio →](03-promocion-dc.md)</sub>
