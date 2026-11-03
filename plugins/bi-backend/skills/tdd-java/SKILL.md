---
name: tdd-java
description: >-
  Disciplina de TDD para los backend services en Java (Spring Boot y Quarkus): ciclo red-green-refactor,
  JUnit 5 + Mockito + AssertJ + Testcontainers, test primero antes de implementar, qué capa testear y con
  qué (unit en la capa de aplicación, integración con Testcontainers), naming y estructura AAA, y cobertura
  mínima 80% en módulos críticos. Usar SIEMPRE que se escriba o modifique lógica de negocio, antes de
  implementarla, y al revisar que un cambio tenga tests. Los criterios de aceptación de la spec
  (spec-driven-development) se traducen en estos tests.
---

# TDD en Java

**Test primero.** Antes de implementar un comportamiento, escribí el test que falla; después el código
mínimo para que pase; después refactorizá. Cada criterio de aceptación de la spec es al menos un test.

## Ciclo red-green-refactor
1. **Red:** test que expresa el comportamiento esperado y falla.
2. **Green:** el código mínimo para que pase.
3. **Refactor:** limpiar sin cambiar comportamiento; los tests siguen verdes.

## Stack
- **JUnit 5** (Jupiter) para estructura.
- **Mockito** para mockear los **puertos de salida** (`port/out`), no la implementación.
- **AssertJ** para aserciones legibles (`assertThat(...)`).
- **Testcontainers** para integración real con DB (no H2 en memoria si la DB destino es PostgreSQL).

## Qué testear y con qué
- **Capa de aplicación (`application/service`)**: unit tests obligatorios. Se mockean los puertos `out`.
- **Adapters de persistencia (`adapter/out/persistence`)**: integración con Testcontainers.
- **Adapters de entrada (`adapter/in/web`)**: slice tests (Spring `@WebMvcTest` / Quarkus `@QuarkusTest`).
- El **dominio** se testea con unit tests puros (sin framework).

## Estructura y naming
- Un test por comportamiento. Nombre descriptivo: `register_should_fail_when_username_exists`.
- Patrón **AAA**: Arrange (preparar), Act (ejecutar), Assert (verificar).
- Verificá también los caminos de error (los `422` con su código de `ResponseEnum`).

## Ejemplo (capa de aplicación, Spring/Quarkus indistinto)
```java
@ExtendWith(MockitoExtension.class)
class RegisterUserServiceTest {

  @Mock IUserRepositoryPort userRepository;
  @InjectMocks RegisterUserService service;

  @Test
  void register_should_fail_when_username_exists() {
    // Arrange
    given(userRepository.existsByUsername("jdoe")).willReturn(true);
    // Act + Assert
    assertThatThrownBy(() -> service.register(new RegisterUserCommand("jdoe")))
        .isInstanceOf(BusinessRuleException.class)
        .extracting("code").isEqualTo(ResponseEnum.RESPONSE_7001.getCode()); // ya existe
  }
}
```

## Cobertura
- Mínimo **80%** en módulos críticos. La cobertura es consecuencia de testear comportamiento, no la meta en sí.
- No escribas tests triviales para inflar el número; cubrí los caminos reales (happy + errores de negocio).

## Notas Spring vs Quarkus
- Spring: `@WebMvcTest`, `@DataJpaTest`, `@SpringBootTest`.
- Quarkus: `@QuarkusTest`, `@QuarkusIntegrationTest`; Testcontainers via Dev Services.
