# Isla Prisma: Rescate de Cristales (prototipo)

Prototipo jugable de la mecánica principal. El juego completo espera la aprobación
de Santiago; ver `PLAN.md` e `docs/investigacion.md`.

## Cómo probarlo

1. En Roblox Studio: **Archivo > Abrir desde archivo** y elige
   `Prototipo-Isla-Prisma.rbxlx` (en Descargas o donde lo guardes).
2. Pulsa **Play**. Apareces en la isla base.
3. Cruza el puente a la **Playa**, toca un cristal para cargarlo y llévalo al
   **altar** (letrero "ENTREGA CRISTALES") para ganar monedas.
4. Con 50 monedas, pisa el pad naranja **VELOCIDAD +2**.
5. Prueba el **Bosque** (30) y el **Volcán** (80): el centinela te persigue si
   cargas un cristal de su zona; si te atrapa, lo pierdes. La lava mata.
6. Revisa la consola con **F9**: no debería salir ningún error rojo.

Si prefieres partir de un lugar vacío: crea un Script en ServerScriptService,
pega el contenido de `Prototipo-Isla-Prisma.lua` y pulsa Play (el script crea
el mapa solo).

## Estructura

- `PLAN.md` — plan del megaplan (objetivo, sistemas, pruebas, riesgos).
- `docs/investigacion.md` — top 10 de diciembre 2026, patrones e idea.
- `docs/skills.md` — herramientas candidatas auditadas en lectura (nada instalado).
- `docs/errores.md` — pruebas hechas aquí y lo que falta probar en Studio.
- `src/` — código Luau por servicio (`ServerScriptService/PrototipoServidor.server.lua`).
- `skills/` — skills propias: construir-mapa, probar-en-studio, balancear-economia.
- `assets/` — solo assets propios o con licencia registrada.
- `tools/generar_prototipo.py` — regenera el `.rbxlx` y el `.lua` desde la misma lista de partes.

## Reglas

Sin claves ni tokens en archivos. Sin assets, mapas ni scripts de otros juegos.
Sin DataStore todavía. `main` (cuando exista el repo) siempre funciona y solo se
une lo probado en Studio.
