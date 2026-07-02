# IRIX/MIPSPro Port de Python 3.6+

## Objetivo
Portar Python 3.6+ a IRIX usando el compilador MIPSPro.

## Requisitos
- IRIX 6.5.x
- MIPSPro 7.4.x (o última versión disponible)
- libxg (opcional, para compatibilidad)

## Estructura del proyecto
```
src/
  - patches/       # Parches para Python 3.6+
  - build/         # Scripts de compilación
  - test/          # Tests para validar el port
  - python-3.10.6.tar.xz  # Código fuente de Python 3.10.6
```

## Pasos para compilar
1. Descargar Python 3.10.6 source
2. Aplicar parches desde `patches/`
3. Compilar con MIPSPro
4. Validar con tests

## Referencias
- [Python Bug #728330 - Don't define _SGAPI on IRIX](https://bugs.python.org/issue728330)
- [IRIXNet Forums - $200 Bounty: Python 3.6+ to IRIX/MIPSPro](https://forums.irixnet.org/thread-3623-post-26484.html)
- [SGI Python Forum Thread](https://forum.classic-computing.de/forum/index.php?thread/36469-sgi-python/)
