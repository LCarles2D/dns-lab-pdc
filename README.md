# Infraestructura DNS Maestro-Esclavo con BIND9 y Docker

Este proyecto implementa una infraestructura de servidores de nombres de dominio (DNS) utilizando un esquema de **Maestro-Esclavo (Master-Slave)**. Está diseñado para ejecutarse en contenedores Docker mediante Docker Compose, facilitando la simulación de transferencia de zonas y resolución de consultas tanto directas como inversas.

---

## 🚀 Arquitectura del Sistema

La solución consta de dos servidores DNS que se comunican a través de una red privada de Docker (`red-dns`, subred `172.23.0.0/24`):

```mermaid
graph TD
    subgraph red-dns ["Red Docker (172.23.0.0/24)"]
        F[frijoli-dns-server <br> 172.23.0.10]
        Q[quesitos-dns-server <br> 172.23.0.30]
    end

    Host[Puerto Host 1053] -.->|Mapeo| F
    Host2[Puerto Host 2053] -.->|Mapeo| Q

    F -->|Transferencia de Zona: frijoli.diana.com y Zona Inversa| Q
    Q -->|Transferencia de Zona: quesitos.diana.com| F
```

### Configuración de Roles y Zonas

| Servidor / Contenedor     | Dirección IP  | Rol: `frijoli.diana.com` | Rol: `quesitos.diana.com` | Rol: `0.23.172.in-addr.arpa` (Inversa) | Puerto Host Mapeado |
| :------------------------ | :------------ | :----------------------- | :------------------------ | :------------------------------------- | :------------------ |
| **`frijoli-dns-server`**  | `172.23.0.10` | **Maestro (Master)**     | Esclavo (Slave)           | **Maestro (Master)**                   | `1053:53` (TCP/UDP) |
| **`quesitos-dns-server`** | `172.23.0.30` | Esclavo (Slave)          | **Maestro (Master)**      | Esclavo (Slave)                        | `2053:53` (TCP/UDP) |

---

## 📁 Estructura del Proyecto

```text
.
├── Dockerfile                  # Imagen base (Ubuntu 22.04 + BIND9)
├── docker-compose.yml          # Orquestación de servicios y red DNS
├── frijoli.diana.com/          # Datos para el servidor frijoli
│   ├── config/
│   │   └── named.conf.local    # Zonas maestro/esclavo locales de frijoli
│   └── zones/
│       ├── db.frijoli.diana.com # Archivo de zona de frijoli (Maestro)
│       └── db.172.23.0         # Archivo de zona inversa (Maestro)
└── quesitos.diana.com/         # Datos para el servidor quesitos
    ├── config/
    │   └── named.conf.local    # Zonas maestro/esclavo locales de quesitos
    └── zones/
        └── db.quesitos.diana.com # Archivo de zona de quesitos (Maestro)
```

---

## 🛠️ Requisitos Previos

- [Docker](https://docs.docker.com/get-docker/)
- [Docker Compose](https://docs.docker.com/compose/install/)
- Herramientas de red para pruebas (como `dig` o `nslookup`)

---

## ⚙️ Despliegue e Inicio

Para compilar las imágenes e iniciar la infraestructura completa, ejecuta el siguiente comando en la raíz del proyecto:

```bash
docker compose up --build -d
```

Este comando:

1. Construirá la imagen base de Ubuntu con BIND9.
2. Creará la red interna `red-dns` con el segmento `172.23.0.0/24`.
3. Iniciará ambos servidores DNS aplicando sus configuraciones y mapeando los puertos correspondientes en tu máquina local.

Para detener los servidores, ejecuta:

```bash
docker compose down
```

---

## 🔍 Pruebas y Validación

Puedes verificar el correcto funcionamiento de los servidores utilizando la herramienta `dig` apuntando a los puertos expuestos en el localhost de tu máquina.

### 1. Probar resolución directa en el servidor Maestro de Frijoli (`1053`)

```bash
dig @127.0.0.1 -p 1053 frijoli.diana.com
dig @127.0.0.1 -p 1053 www.frijoli.diana.com
dig @127.0.0.1 -p 1053 db.frijoli.diana.com
```

### 2. Probar resolución directa en el servidor Maestro de Quesitos (`2053`)

```bash
dig @127.0.0.1 -p 2053 quesitos.diana.com
dig @127.0.0.1 -p 2053 www.quesitos.diana.com
dig @127.0.0.1 -p 2053 db.quesitos.diana.com
```

### 3. Verificar Transferencia de Zonas (Esclavos)

- **Frijoli** debe resolver consultas de `quesitos.diana.com` ya que es su esclavo:
  ```bash
  dig @127.0.0.1 -p 1053 quesitos.diana.com
  ```
- **Quesitos** debe resolver consultas de `frijoli.diana.com` ya que es su esclavo:
  ```bash
  dig @127.0.0.1 -p 2053 frijoli.diana.com
  ```

### 4. Verificar Resolución Inversa

- Consultar la IP `172.23.0.10` en el servidor de Frijoli:
  ```bash
  dig @127.0.0.1 -p 1053 -x 172.23.0.10
  ```
- Consultar la IP `172.23.0.30` en el servidor de Quesitos (esclavo de la zona inversa):
  ```bash
  dig @127.0.0.1 -p 2053 -x 172.23.0.30
  ```
