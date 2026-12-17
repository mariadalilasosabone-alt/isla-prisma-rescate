# Skills y herramientas candidatas — auditoría en solo lectura

Fecha: 2026-12-17. **No se instaló ni ejecutó nada de terceros.** La auditoría fue
lectura de resultados, licencias y un SKILL.md completo (roblox-testing). Antes de
usar cualquier candidata hay que leer su repositorio oficial completo y fijar versión.

| Candidata | Origen | Licencia (si consta) | Semáforo | Motivo |
|---|---|---|---|---|
| Rojo | github.com/rojo-rbx/rojo | MPL-2.0 (docs.rs) | 🟢 Verde candidata | Sincroniza archivos con Studio; estándar del ecosistema. Instalar solo tras leer el repo oficial y fijar versión; el plugin de Studio también se audita. |
| Wally | github.com/UpliftGames/wally | MPL-2.0 | 🟡 Amarillo | Gestor de paquetes Luau: cada paquete descargado es código de terceros y exige auditoría propia antes de usarlo. |
| luau-lsp | github.com/JohnnyMorganz/luau-lsp | MIT (referencia consultada) | 🟢 Verde candidata | Análisis de tipos Luau fuera de Studio; no ejecuta el juego. Verificar licencia en el repo al instalar. |
| Selene | github.com/Kampfkarren/selene | MPL-2.0 | 🟢 Verde candidata | Linter Lua/Luau; solo lee código. |
| StyLua | github.com/JohnnyMorganz/StyLua | MPL-2.0 | 🟢 Verde candidata | Formateador Lua/Luau; solo reescribe formato. |
| Lune | github.com/lune-org/lune | MPL-2.0 | 🟡 Amarillo | Runtime Luau fuera de Roblox: ejecuta scripts, así que solo scripts propios revisados; útil para pruebas sin Studio. |
| TestEZ | github.com/Roblox/testez | Apache-2.0 | 🟡 Amarillo | Framework de pruebas oficial pero sin desarrollo activo (último release citado v0.4.2, 2022); la comunidad se movió a Jest Lua. Evaluar Jest Lua antes de adoptar. |
| Jest Lua | jsdotlua/jest-lua | No verificada en esta tarea | 🟡 Amarillo | Alternativa moderna de pruebas en Studio; falta verificar licencia y leer el repo. |
| roblox-game-skill | github.com/brockmartin/roblox-game-skill | No consta en lo revisado | 🔴 Rojo para copiar/instalar | Sin licencia clara no se copia texto ni scripts; solo se aprenden principios generales (Rojo/Wally/Selene/StyLua/Lune). |
| roblox-suite / roblox-testing | github.com/nonlooped/roblox-suite | MIT según directorio; SKILL.md leído completo el 2026-12-17 | 🟡 Amarillo | El SKILL.md leído es guía de pruebas con fuentes oficiales, sin comandos destructivos ni exfiltración; faltan por leer sus referencias enlazadas. No instalado. |
| Rojo Manager | github.com/lClayk/Rojo-Manager | GPL-3.0 | 🔴 Rojo por ahora | App con MCP que puede ejecutar Luau en Studio: superficie de riesgo alta y licencia copyleft; no usar sin auditoría profunda y aprobación. |
| rbx-native | github.com/chteau/rbx-native | MIT | 🔴 Fuera de alcance | Editor no oficial estilo Studio; no necesario para este proyecto. |
| EasyVFX | github.com/VuxSussy/EasyVFX | MIT (en búsqueda) | 🟡 Amarillo | Plugin de efectos no auditado; no usar efectos sin revisar código y origen. |

## Decisión para esta entrega

Ninguna herramienta de terceros se instaló. El prototipo se generó con Python propio
(`tools/generar_prototipo.py`) y se compiló con el Luau oficial ya presente en
`/tmp/luau-test/luau-compile`. Cuando Santiago apruebe la idea y exista el repo,
las primeras candidatas a auditar en profundidad serían Rojo + luau-lsp + Selene +
StyLua (verdes), y Jest Lua para pruebas.

Skills propias creadas en `skills/`: construir-mapa, probar-en-studio,
balancear-economia.
