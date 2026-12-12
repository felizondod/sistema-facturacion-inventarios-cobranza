\# Guía de Referencia — Entorno, Git y GitHub



\## 1. Datos del Proyecto y Repositorio

\* \*\*Ruta local:\*\* C:\\Proyectos\\sistema-facturacion-inventarios-cobranza

\* \*\*Usuario GitHub:\*\* felizondod (fernandoelizondod@gmail.com)

\* \*\*Repositorio remoto:\*\* https://github.com/felizondod/sistema-facturacion-inventarios-cobranza

\* \*\*Rama principal:\*\* main

\* \*\*Arquitectura de carpetas:\*\*

&#x20; \* `app/`: Código fuente del sistema web (Python / Django)

&#x20; \* `docs/`: Documentación funcional, manuales, reglas de negocio y diagramas As-Is / To-Be

&#x20; \* `sql/`: Scripts de base de datos, DDL y consultas (PostgreSQL)

&#x20; \* `analytics/`: Modelos estrella y tableros (Power Query / Power BI Desktop)

&#x20; \* `colab/`: Cuadernos de pruebas, limpieza de datos y prototipos (Google Colab)



\## 2. Manual Replicable: Crear y Conectar un Proyecto Nuevo desde Cero



\### A. Preparación local en Windows (CMD)

1\. Crear carpeta raíz y subcarpetas:

cmd

mkdir C:\\Proyectos\\nombre-del-proyecto

cd C:\\Proyectos\\nombre-del-proyecto

mkdir app docs sql analytics colab

2\. Crear archivos `.gitkeep` para que GitHub muestre las carpetas vacías:

cmd

type nul > app.gitkeep \& type nul > docs.gitkeep \& type nul > sql.gitkeep \& type nul > analytics.gitkeep \& type nul > colab.gitkeep

3\. Crear `README.md` y `.gitignore` (excluyendo `venv/`, `\_\_pycache\_\_/`, `.env`, archivos temporales de Office/Power BI).

4\. Inicializar Git en la rama `main`:

cmd

git init -b main

git add .

git commit -m "Estructura inicial del proyecto"

\### B. Creación y enlace con GitHub

1\. Entrar a github.com -> \*\*+\*\* -> \*\*New repository\*\*.

2\. Escribir el nombre del repositorio, dejar desactivados \*\*Add README\*\*, \*\*Add .gitignore\*\* y \*\*Add license\*\*, y presionar \*\*Create repository\*\*.

3\. Enlazar la carpeta local y subir la rama `main`:

cmd

git remote add origin https://github.com/felizondod/NOMBRE-DEL-REPOSITORIO.git

git push -u origin main

\*(Nota: Si la ventana de Git Credential Manager se abre en Edge y tu sesión de Google está en Chrome, copia la URL de autenticación a Chrome y haz clic en \*\*Continue with Google\*\* -> \*\*Authorize git-ecosystem\*\*).\*



\## 3. Flujo Diario de Trabajo (Control de Versiones)

1\. Ubicarse en la raíz del proyecto:

cmd

cd C:\\Proyectos\\sistema-facturacion-inventarios-cobranza

2\. Revisar cambios pendientes:

cmd

git status

3\. Preparar, guardar punto de control y respaldar en GitHub:

cmd

git add .

git commit -m "Descripción clara de tu avance"

git push

\## 4. Reglas de Higiene del Repositorio

\* \*\*Nunca\*\* subir contraseñas, llaves secretas ni archivos `.env`.

\* \*\*Nunca\*\* subir la carpeta del entorno virtual (`venv/`) ni respaldos pesados de bases de datos.

\* \*\*Siempre\*\* revisar con `git status` antes de ejecutar `git add .`.



