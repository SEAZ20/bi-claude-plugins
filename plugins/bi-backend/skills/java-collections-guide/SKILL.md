---
name: java-collections-guide
description: >-
  Guía para elegir la colección correcta en Java según el caso de uso: List vs Set vs Map vs Deque, cuándo
  ArrayList/LinkedList, HashMap/TreeMap/LinkedHashMap, HashSet/TreeSet, ArrayDeque, colecciones inmutables,
  EnumMap/EnumSet y colecciones concurrentes. Usar al declarar estructuras de datos, al revisar código con
  colecciones, o cuando hay dudas de performance/semántica en el manejo de datos en memoria.
---

# Java Collections — guía de elección

Programá contra la **interfaz** (`List`, `Set`, `Map`), no la implementación. Elegí la implementación
según semántica (orden, unicidad, clave-valor) y performance.

## Árbol de decisión

**¿Pares clave-valor?** → `Map`
- General, sin orden: `HashMap`.
- Orden de inserción: `LinkedHashMap`.
- Orden por clave: `TreeMap`.
- Clave es un enum: `EnumMap` (más rápido y compacto).

**¿Elementos únicos?** → `Set`
- General, sin orden: `HashSet`.
- Orden de inserción: `LinkedHashSet`.
- Orden natural/comparador: `TreeSet`.
- Elementos enum: `EnumSet`.

**¿Pila o cola (extremos)?** → `Deque`
- Usá `ArrayDeque` para pila (LIFO) y cola (FIFO). Evitá `Stack` (legacy) y `LinkedList` como cola.

**¿Secuencia indexada / permite duplicados?** → `List`
- Por defecto `ArrayList` (acceso por índice O(1), recorrido rápido).
- `LinkedList` solo si hacés muchas inserciones/borrados en los extremos y casi no accedés por índice (raro).

## Reglas prácticas
- **Inmutables para constantes/retornos fijos:** `List.of(...)`, `Set.of(...)`, `Map.of(...)`. No se modifican.
- **Capacidad inicial** si conocés el tamaño aproximado: `new ArrayList<>(expectedSize)`, `new HashMap<>(n)`.
  Evita rehashings/resizes.
- **Concurrencia:** `ConcurrentHashMap` en vez de `Collections.synchronizedMap`; `CopyOnWriteArrayList` para
  listas con muchas lecturas y pocas escrituras. No compartas `HashMap`/`ArrayList` entre hilos sin sincronizar.
- Devolvé `Collections.emptyList()` / `[]`, **nunca `null`**, para colecciones vacías (alinea con los contratos).

## Esto sí / esto no
```java
// Sí: interfaz + impl adecuada + inmutable de retorno
Map<UserStatus, Integer> counts = new EnumMap<>(UserStatus.class);
List<String> roles = List.of("ADMIN", "USER");

// No: tipo concreto en la firma, LinkedList como cola, null para vacío
public ArrayList<String> getRoles() { return null; }   // ❌
```
