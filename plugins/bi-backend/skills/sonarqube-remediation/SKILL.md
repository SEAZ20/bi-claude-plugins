---
name: sonarqube-remediation
description: >-
  Ayuda a resolver hallazgos de SonarQube del pipeline (bugs, code smells, vulnerabilities, security
  hotspots, cobertura y duplicaciones) corrigiendo la causa raíz sin silenciar reglas. Usar cuando el
  Quality Gate falla o al limpiar deuda técnica reportada por Sonar. Las correcciones deben respetar las
  convenciones del equipo (ResponseEnum, hexagonal, contratos) y no romper tests.
---

# SonarQube — remediación

Objetivo: pasar el Quality Gate **arreglando la causa**, no silenciando reglas.

## Cómo trabajar un hallazgo
1. Identificá el issue (regla, archivo, línea, severidad).
2. Entendé **qué regla** se viola y por qué (no solo el síntoma).
3. Aplicá el **fix mínimo y seguro** que elimina la causa.
4. Verificá que **los tests siguen pasando** y que no introducís un nuevo issue.
5. Re-corré el análisis.

## Priorización
- Por severidad: **Blocker → Critical → Major** primero; Minor/Info después.
- Por tipo: **Bugs** y **Vulnerabilities/Security Hotspots** antes que Code Smells.
- **Cobertura** y **Duplicaciones** suelen ser condición del Quality Gate: agregá tests reales (ver tdd-java)
  y extraé el código duplicado a un método/clase común.

## Patrones frecuentes y su arreglo
- **Cognitive/Cyclomatic Complexity alta:** extraé métodos, aplicá early-return, simplificá condicionales.
- **Recursos no cerrados:** usá try-with-resources.
- **NPE potencial:** `Optional`, validación temprana, o evitar `null` (alinea con los contratos).
- **`==` en strings / equals mal hecho:** `equals`/`Objects.equals`.
- **Excepción genérica capturada y tragada:** capturá lo específico y logueá con el nivel correcto (ver logging).
- **Constantes duplicadas / magic numbers:** extraé a constante `UPPER_SNAKE_CASE`.

## Reglas
- **No abuses de `//NOSONAR`** ni desactives reglas para "pasar". Solo se suprime un hallazgo si es un
  **falso positivo justificado**, documentando el motivo en el PR.
- No bajes el umbral del Quality Gate para que pase.
- El fix no debe romper el contrato (`ResponseDto`/`ResponseEnum`) ni la regla de dependencia hexagonal.
- Si un hallazgo es de seguridad y se solapa con Checkmarx, coordiná con `checkmarx-remediation`.
