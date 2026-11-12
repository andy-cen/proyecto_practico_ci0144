# Proyecto Práctico CI-0144

Repositorio del **Proyecto Práctico del curso CI-0144 – Diseño y Operación de Servicios de Infraestructura** de la **Universidad de Costa Rica**.

El proyecto comprende el diseño, implementación y operación de una infraestructura tecnológica distribuida entre **San José (SJO), Limón (LIM) y Cartago (CAR)**.

## Integrantes

| Nombre |
|---|
| Marco Calderón Guevara |
| Andy Cen Wu |
| Juliana Rodríguez Mora |

---

## Etapa 1 – Infraestructura de borde

Durante la **[Etapa 1](./etapa_1/)** se implementó la infraestructura de borde de las tres sedes: San José (central), Limón y Cartago.

La implementación incluye segmentación mediante **VLAN**, firewall con `nftables`, NAT, acceso administrativo mediante **SSH**, protección con **Fail2Ban**, sincronización mediante **Chrony** y una malla completa de túneles **IPsec** entre sedes.

### Infraestructura por sede

#### [San José (SJO)](./etapa_1/san_josé/)

| Recurso | Descripción |
|---|---|
| [Capturas](./etapa_1/san_josé/capturas/) | Evidencias y pruebas realizadas |
| [Chrony](./etapa_1/san_josé/chrony/) | Sincronización de tiempo |
| [Fail2Ban](./etapa_1/san_josé/fail2ban/) | Protección del acceso SSH |
| [Firewall](./etapa_1/san_josé/firewall/) | Reglas y configuración de `nftables` |
| [IPsec](./etapa_1/san_josé/ipsec/) | Túneles IPsec |
| [Network](./etapa_1/san_josé/network/) | Interfaces, VLAN y direccionamiento |
| [SSH](./etapa_1/san_josé/ssh/) | Acceso administrativo |

#### [Limón (LIM)](./etapa_1/limón/)

| Recurso | Descripción |
|---|---|
| [Capturas](./etapa_1/limón/capturas/) | Evidencias y pruebas realizadas |
| [Chrony](./etapa_1/limón/chrony/) | Sincronización de tiempo |
| [Fail2Ban](./etapa_1/limón/fail2ban/) | Protección del acceso SSH |
| [Firewall](./etapa_1/limón/firewall/) | Reglas y configuración de `nftables` |
| [IPsec](./etapa_1/limón/ipsec/) | Túneles IPsec |
| [Network](./etapa_1/limón/network/) | Interfaces, VLAN y direccionamiento |
| [SSH](./etapa_1/limón/ssh/) | Acceso administrativo |

#### [Cartago (CAR)](./etapa_1/cartago/)

| Recurso | Descripción |
|---|---|
| [Capturas](./etapa_1/cartago/capturas/) | Evidencias y pruebas realizadas |
| [Chrony](./etapa_1/cartago/chrony/) | Sincronización de tiempo |
| [Fail2Ban](./etapa_1/cartago/fail2ban/) | Protección del acceso SSH |
| [Firewall](./etapa_1/cartago/firewall/) | Reglas y configuración de `nftables` |
| [IPsec](./etapa_1/cartago/ipsec/) | Túneles IPsec |
| [Network](./etapa_1/cartago/network/) | Interfaces, VLAN y direccionamiento |
| [SSH](./etapa_1/cartago/ssh/) | Acceso administrativo |

### Documentación y evidencias

- [Capturas generales](./etapa_1/capturas/)
- [Anexo 2](./etapa_1/capturas/anexo_2/)
- [Documentos](./etapa_1/docs/)
- [Figuras de arquitectura](./etapa_1/figuras/)

---

## Etapa 2 – Servicios de infraestructura y operación

Durante la **[Etapa 2](./etapa_2/)** se amplió la infraestructura con servicios de red, monitoreo, centralización de registros y automatización.

La implementación comprende:

- **Segmentación y seguridad:** VLAN y políticas de filtrado con `nftables` entre clientes, servidores internos, DMZ y administración.
- **DHCP:** ISC Kea, reservas MAC, DHCP Relay y alta disponibilidad `hot-standby` entre SJO y LIM.
- **DNS:** primario oculto en SJO, secundarios autoritativos en LIM y CAR, transferencias TSIG, actualizaciones dinámicas y DNSSEC.
- **Resolución recursiva:** resolvedor DNS interno independiente en SJO, con restricciones de acceso.
- **Monitoreo:** Prometheus, Grafana, Node Exporter, Blackbox Exporter y Alertmanager para infraestructura, DHCP, DNS e IPsec.
- **Registros y alertas:** `rsyslog`, rotación y retención de registros, tableros y notificaciones mediante Telegram.
- **Automatización:** despliegue de zonas DNS, respaldos diarios de configuraciones y verificaciones periódicas de servicios.

### Infraestructura por sede

#### [San José (SJO)](./etapa_2/san_josé/)

Sede central de DNS, resolución recursiva y monitoreo.

| Servidor | Función |
|---|---|
| [firewall01](./etapa_2/san_josé/firewall01/) | Seguridad perimetral, segmentación, enrutamiento, IPsec y DHCP Relay |
| [dhcp01](./etapa_2/san_josé/dhcp01/) | DHCP principal, reservas, alta disponibilidad y actualizaciones DNS |
| [dns01](./etapa_2/san_josé/dns01/) | DNS primario oculto, zonas, DNSSEC y despliegue automatizado |
| [resolver01](./etapa_2/san_josé/resolver01/) | Resolución DNS recursiva interna |
| [monitoreo01](./etapa_2/san_josé/monitoreo01/) | Prometheus, Grafana, Alertmanager y centralización de registros |

#### [Limón (LIM)](./etapa_2/limón/)

Sede con servicios locales y mecanismos de redundancia.

| Servidor | Función |
|---|---|
| [firewall01](./etapa_2/limón/firewall01/) | Seguridad perimetral, segmentación, enrutamiento, IPsec y DHCP Relay |
| [dhcp01](./etapa_2/limón/dhcp01/) | DHCP secundario `hot-standby`, reservas y actualizaciones DNS |
| [dns01](./etapa_2/limón/dns01/) | DNS secundario autoritativo y transferencias TSIG |

#### [Cartago (CAR)](./etapa_2/cartago/)

Sede con DHCP local y participación en el DNS autoritativo distribuido.

| Servidor | Función |
|---|---|
| [firewall01](./etapa_2/cartago/firewall01/) | Seguridad perimetral, segmentación, enrutamiento, IPsec y DHCP Relay |
| [dhcp01](./etapa_2/cartago/dhcp01/) | DHCP local, ámbitos y reservas |
| [dns01](./etapa_2/cartago/dns01/) | DNS secundario autoritativo y transferencias TSIG |

### Vistas de arquitectura

| Vista | Descripción |
|---|---|
| [Contexto y despliegue](./etapa_2/figuras/Vista%201%20-%20Contexto%20y%20despliegue.svg) | Componentes y servicios por sede |
| [Red y comunicaciones](./etapa_2/figuras/Vista%202%20-%20Red%20y%20comunicaciones.svg) | Segmentación, direccionamiento y flujos |
| [Seguridad](./etapa_2/figuras/Vista%203%20-%20Seguridad.svg) | Zonas de confianza y controles de acceso |
| [Operación y gestión](./etapa_2/figuras/Vista%204%20-%20Operación%20y%20gestión.svg) | Monitoreo, registros, respaldos y administración |

---

## Etapa 3 – Identidad, almacenamiento y recuperación

Durante la **[Etapa 3](./etapa_3/)** se incorporaron servicios de identidad centralizada, almacenamiento seguro, certificados, respaldo y endurecimiento de servidores sobre la infraestructura existente.

La implementación comprende:

- **FreeIPA:** dominio `ipa.g04.ci0144.cr`, realm `IPA.G04.CI0144.CR` y réplicas en SJO, LIM y CAR, con DNS integrado y autenticación LDAP/Kerberos.
- **Identidad y acceso:** inscripción de servidores mediante SSSD, 15 usuarios en cinco grupos, políticas HBAC y reglas sudo de mínimo privilegio.
- **Certificados:** CA interna en SJO y LIM; certificado TLS para Grafana, HTTPS mediante Apache y renovación automática con `certmonger`.
- **Archivos:** NFSv4.1 con `sec=krb5p`, directorios personales mediante `autofs`, espacios por grupo con ACL POSIX y cuotas XFS por usuario y unidad.
- **Respaldos y recuperación:** respaldo automatizado de FreeIPA hacia LIM; ReaR en `dns01.sjo` y `dhcp01.lim`, con prueba de restauración de `dns01.sjo`.
- **Endurecimiento:** OpenSCAP con perfil CIS Level 1 Server, 15 hallazgos remediados, SELinux `Enforcing` en los servidores Rocky Linux y actualizaciones automáticas de seguridad mediante `dnf-automatic`.

### Infraestructura por sede

La Etapa 3 **mantiene todos los servidores de las etapas anteriores** y agrega FreeIPA en las tres sedes y almacenamiento NFS en SJO. Las funciones existentes de DNS, DHCP, firewall, resolución y monitoreo continúan operativas.

#### [San José (SJO)](./etapa_3/san_josé/)

| Servidor | Función |
|---|---|
| [firewall01](./etapa_3/san_josé/firewall01/) | Firewall, VLAN, NAT, IPsec y DHCP Relay |
| [dhcp01](./etapa_3/san_josé/dhcp01/) | DHCP principal, reservas y alta disponibilidad |
| [dns01](./etapa_3/san_josé/dns01/) | DNS primario oculto, DNSSEC, automatización y recuperación mediante ReaR |
| [resolver01](./etapa_3/san_josé/resolver01/) | Resolución DNS recursiva interna |
| [monitoreo01](./etapa_3/san_josé/monitoreo01/) | Monitoreo, registros, HTTPS de Grafana y evaluación OpenSCAP |
| [ipa01](./etapa_3/san_josé/ipa01/) | FreeIPA principal: LDAP, Kerberos, DNS integrado, CA y respaldos |
| [archivos01](./etapa_3/san_josé/archivos01/) | NFSv4.1 con Kerberos, directorios personales, ACL y cuotas XFS |

#### [Limón (LIM)](./etapa_3/limón/)

| Servidor | Función |
|---|---|
| [firewall01](./etapa_3/limón/firewall01/) | Firewall, VLAN, NAT, IPsec y DHCP Relay |
| [dhcp01](./etapa_3/limón/dhcp01/) | DHCP secundario `hot-standby` y respaldo mediante ReaR |
| [dns01](./etapa_3/limón/dns01/) | DNS secundario autoritativo y transferencias TSIG |
| [ipa01](./etapa_3/limón/ipa01/) | Réplica FreeIPA con DNS y CA; recepción de respaldos FreeIPA y repositorio NFS para ReaR |

#### [Cartago (CAR)](./etapa_3/cartago/)

| Servidor | Función |
|---|---|
| [firewall01](./etapa_3/cartago/firewall01/) | Firewall, VLAN, NAT, IPsec y DHCP Relay |
| [dhcp01](./etapa_3/cartago/dhcp01/) | DHCP local, ámbitos y reservas |
| [dns01](./etapa_3/cartago/dns01/) | DNS secundario autoritativo y transferencias TSIG |
| [ipa01](./etapa_3/cartago/ipa01/) | Réplica FreeIPA para LDAP, Kerberos y DNS integrado, sin CA |

### Documentación y arquitectura

La Etapa 3 incorpora los resultados de integración, las pruebas de autenticación y permisos, las evidencias de respaldo y recuperación y la comparación OpenSCAP antes/después. También actualiza las cuatro vistas de **contexto y despliegue**, **red y comunicaciones**, **seguridad** y **operación y gestión**.

- [Resultados](./etapa_3/resultados/)
- [Figuras de arquitectura](./etapa_3/figuras/)

---

## Estructura del repositorio

```text
proyecto_practico_ci0144/
├── README.md
├── etapa_1/
│   ├── capturas/
│   │   └── anexo_2/
│   ├── cartago/
│   │   ├── capturas/
│   │   ├── chrony/
│   │   ├── fail2ban/
│   │   ├── firewall/
│   │   ├── ipsec/
│   │   ├── network/
│   │   └── ssh/
│   ├── docs/
│   ├── figuras/
│   ├── limón/
│   │   ├── capturas/
│   │   ├── chrony/
│   │   ├── fail2ban/
│   │   ├── firewall/
│   │   ├── ipsec/
│   │   ├── network/
│   │   └── ssh/
│   └── san_josé/
│       ├── capturas/
│       ├── chrony/
│       ├── fail2ban/
│       ├── firewall/
│       ├── ipsec/
│       ├── network/
│       └── ssh/
├── etapa_2/
│   ├── cartago/
│   │   ├── dhcp01/
│   │   ├── dns01/
│   │   └── firewall01/
│   ├── figuras/
│   ├── limón/
│   │   ├── dhcp01/
│   │   ├── dns01/
│   │   └── firewall01/
│   └── san_josé/
│       ├── dhcp01/
│       ├── dns01/
│       ├── firewall01/
│       ├── monitoreo01/
│       └── resolver01/
└── etapa_3/
    ├── docs/
    ├── figuras/
    ├── cartago/
    │   ├── dhcp01/
    │   ├── dns01/
    │   ├── firewall01/
    │   └── ipa01/
    ├── limón/
    │   ├── dhcp01/
    │   ├── dns01/
    │   ├── firewall01/
    │   └── ipa01/
    └── san_josé/
        ├── archivos01/
        ├── dhcp01/
        ├── dns01/
        ├── firewall01/
        ├── ipa01/
        ├── monitoreo01/
        └── resolver01/
```

Cada etapa y sede organiza sus configuraciones, scripts, documentación y evidencias por separado para facilitar la revisión y la trazabilidad. La estructura de `etapa_3/` refleja todos los servidores vigentes, incluso aquellos cuya configuración principal se documentó en etapas previas. **No deben publicarse respaldos completos, keytabs Kerberos, contraseñas, claves privadas de la CA ni archivos que contengan otros secretos.**

---

**CI-0144 – Diseño y Operación de Servicios de Infraestructura**  
**Universidad de Costa Rica – II Semestre, 2026**
