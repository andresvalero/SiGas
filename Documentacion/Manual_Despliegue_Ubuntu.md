# Guía de Despliegue en Ubuntu Server (Linux) - SIGAS

Este documento detalla los pasos para instalar, configurar y ejecutar el **Sistema de Gestión de Activos y Soporte (SIGAS)** en **Ubuntu Server (Linux)**, cumpliendo con la arquitectura definida en el `README.md`.

---

## Opción A: Despliegue con Docker (Basado en Ubuntu Server)

El archivo `Dockerfile` ha sido configurado para utilizar la imagen oficial de **Ubuntu Server 22.04 LTS**, instalando OpenJDK 17 y Apache Tomcat 9 de forma automatizada.

### 1. Iniciar el servicio de Docker
```bash
sudo systemctl start docker
sudo systemctl enable docker
```

### 2. Levantar la aplicación y la base de datos
Desde la raíz del proyecto (`SiGas/`):
```bash
docker compose up --build -d
```

### 3. Verificar el estado
```bash
docker compose ps
docker compose logs -f
```

La aplicación estará accesible en:
👉 `http://<IP-DEL-SERVIDOR>:8080/SiGas/`

---

## Opción B: Despliegue Nativo en Ubuntu Server (Sin Docker)

Instrucciones para configurar un servidor Ubuntu Server físico, máquina virtual o instancia en la nube (AWS EC2 / VPS).

### 1. Actualizar el sistema e instalar dependencias
```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y openjdk-17-jdk mysql-server wget curl git
```

Verificar la instalación de Java:
```bash
java -version
```

---

### 2. Configurar la Base de Datos MySQL

1. Iniciar y habilitar MySQL:
   ```bash
   sudo systemctl start mysql
   sudo systemctl enable mysql
   ```

2. Entrar a MySQL y configurar la contraseña requerida por el backend:
   ```bash
   sudo mysql
   ```
   Dentro de la consola de MySQL:
   ```sql
   ALTER USER 'root'@'localhost' IDENTIFIED WITH mysql_native_password BY 'SIGAS123';
   FLUSH PRIVILEGES;
   EXIT;
   ```

3. Cargar la base de datos y datos iniciales:
   ```bash
   mysql -u root -pSIGAS123 < "Base de datos/script_sigas.sql"
   ```

4. Habilitar el puerto 4463 (requerido por el código Java actual):
   Editar la configuración de MySQL:
   ```bash
   sudo nano /etc/mysql/mysql.conf.d/mysqld.cnf
   ```
   Agregar o modificar debajo de `[mysqld]`:
   ```ini
   port = 4463
   ```
   Reiniciar MySQL:
   ```bash
   sudo systemctl restart mysql
   ```

*(Nota alternativa rápida sin editar config: `sudo apt install socat && socat TCP-LISTEN:4463,fork TCP:127.0.0.1:3306 &`)*

---

### 3. Instalar y Configurar Apache Tomcat 9

1. Descargar Tomcat 9:
   ```bash
   cd /tmp
   wget https://archive.apache.org/dist/tomcat/tomcat-9/v9.0.86/bin/apache-tomcat-9.0.86.tar.gz
   sudo mkdir -p /opt/tomcat
   sudo tar -xzf apache-tomcat-9.0.86.tar.gz -C /opt/tomcat --strip-components=1
   ```

2. Dar permisos de ejecución a los binarios de Tomcat:
   ```bash
   sudo chmod +x /opt/tomcat/bin/*.sh
   ```

3. (Opcional) Crear el servicio `systemd` para Tomcat:
   Crear `/etc/systemd/system/tomcat.service`:
   ```ini
   [Unit]
   Description=Apache Tomcat 9 Web Application Container
   After=network.target

   [Service]
   Type=forking
   Environment=JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
   Environment=CATALINA_HOME=/opt/tomcat
   Environment=CATALINA_BASE=/opt/tomcat
   ExecStart=/opt/tomcat/bin/startup.sh
   ExecStop=/opt/tomcat/bin/shutdown.sh
   User=root
   Group=root

   [Install]
   WantedBy=multi-user.target
   ```
   Habilitar el servicio:
   ```bash
   sudo systemctl daemon-reload
   sudo systemctl enable --now tomcat
   ```

---

### 4. Compilar y Desplegar SiGas

1. Compilar las clases Java:
   ```bash
   chmod +x compilar.sh
   ./compilar.sh
   ```

2. Desplegar la aplicación en Tomcat:
   ```bash
   sudo cp -r . /opt/tomcat/webapps/SiGas
   ```
   *(o crear un enlace simbólico: `sudo ln -s $(pwd) /opt/tomcat/webapps/SiGas`)*

3. Reiniciar Tomcat si está corriendo como servicio:
   ```bash
   sudo systemctl restart tomcat
   ```
   *(O manualmente: `/opt/tomcat/bin/shutdown.sh && /opt/tomcat/bin/startup.sh`)*

---

### 5. Acceso y Credenciales

* **URL del sistema:** `http://<IP-O-DOMINIO>:8080/SiGas/`
* **Usuario Administrador:** `admin@saltillo.tecnm.mx`
* **Contraseña:** `admin123`

