---
name: checkmarx-remediation
description: >-
  Ayuda a resolver hallazgos SAST de Checkmarx (vulnerabilidades de seguridad como inyección SQL, XSS, path
  traversal, SSRF, secretos hardcodeados, criptografía débil, deserialización insegura) remediando en el
  punto correcto del flujo de datos. Usar cuando el scan de Checkmarx reporta vulnerabilidades en el
  pipeline. Las correcciones se alinean con las reglas de seguridad de backend-service-conventions.
---

# Checkmarx — remediación (SAST)

Objetivo: cerrar las vulnerabilidades reportadas remediando en el **punto correcto del data flow**
(entre el *source* y el *sink*), no enmascarándolas.

## Cómo trabajar un hallazgo
1. Leé el hallazgo: categoría (ej. SQL Injection), **source** (entrada no confiable) y **sink** (donde se usa).
2. Seguí el **flujo de datos** del source al sink.
3. Remediá donde corresponde: validar/sanitizar/escapar en el borde, o usar la API segura en el sink.
4. Verificá que el fix no rompe funcionalidad ni tests.
5. Re-corré el scan.

## Categorías frecuentes y remediación
- **SQL/NoSQL Injection:** usá **queries parametrizadas** / el ORM (Spring Data, Panache). Nunca concatenes
  input en la query (alinea con la convención de DB: evitar SQL crudo).
- **XSS / Reflected input:** escapá/encodeá la salida; validá el input; no devuelvas input crudo.
- **Path Traversal:** canonicalizá y validá rutas contra una base permitida; no uses input directo en paths.
- **SSRF:** validá y limitá los destinos de las llamadas salientes (allow-list de hosts/servicios internos).
- **Hardcoded secrets / credentials:** mové a **variables de entorno**; nunca en código ni en logs.
- **Weak crypto / hashing:** algoritmos vigentes; contraseñas con **bcrypt** o equivalente (no MD5/SHA1).
- **Insecure deserialization:** evitá deserializar datos no confiables; validá tipos/esquema.
- **Sensitive data exposure:** ofuscá datos sensibles en logs y respuestas; sin stack traces/SQL en `message`.

## Reglas
- Remediá la **causa**, no agregues supresiones para "pasar el gate".
- Un hallazgo solo se marca como **No Exploitable / falso positivo** con justificación técnica clara,
  documentada en el PR y aprobada por seguridad.
- El fix respeta los contratos y la arquitectura hexagonal; la validación de entrada vive en el borde
  (`adapter/in/web`), no filtrándose al dominio.
- Si el hallazgo se solapa con un Security Hotspot de Sonar, coordiná con `sonarqube-remediation`.

> Esta skill es para **remediar** vulnerabilidades en tu propio código, no para construir ni explotar ataques.
