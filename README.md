# Isla Prisma: Rescate de Cristales v0.2

Idea aprobada por Santiago («elije tu el mejor»). v0.2 detallada en rama
`sistema-detalle-v02`; falta su prueba en Studio antes de unir a `main` o
publicar. Ver `PLAN.md` e `docs/investigacion.md`.

## Cómo probarlo

1. En Roblox Studio: **Archivo > Abrir desde archivo** y elige
   `Isla-Prisma-v0.2.rbxlx` (en Descargas o donde lo guardes).
2. Pulsa **Play**. Apareces en la isla base.
3. Cruza el puente a la **Playa**, toca un cristal para cargarlo y llévalo al
   **altar** (letrero "ENTREGA CRISTALES") para ganar monedas.
4. Con 50 monedas, pisa el pad naranja **VELOCIDAD +2**.
5. Prueba el **Bosque** (30) y el **Volcán** (80): el centinela te persigue si
   cargas un cristal de su zona; si te atrapa, lo pierdes. La lava mata.
6. Revisa la consola con **F9**: no debería salir ningún error rojo.

Si prefieres partir de un lugar vacío: crea un Script en ServerScriptService,
pega el contenido de `Isla-Prisma-v0.2.lua` y pulsa Play (el script crea
el mapa solo).

## Estructura

- `PLAN.md` — plan del megaplan (objetivo, sistemas, pruebas, riesgos).
- `docs/investigacion.md` — top 10 de diciembre 2026, patrones e idea.
- `docs/skills.md` — herramientas candidatas auditadas en lectura (nada instalado).
- `docs/errores.md` — pruebas hechas aquí y lo que falta probar en Studio.
- `src/` — código Luau por servicio (`ServerScriptService/IslaPrismaServidor.server.lua`,
  `StarterGui/HudCliente.client.lua`; el prototipo queda como referencia).
- `skills/` — skills propias: construir-mapa, probar-en-studio, balancear-economia.
- `assets/` — solo assets propios o con licencia registrada.
- `tools/generar_prototipo.py` / `tools/generar_v02.py` — regeneran el `.rbxlx`
  y el `.lua` de cada versión desde la misma lista de partes.

## Reglas

Sin claves ni tokens en archivos. Sin assets, mapas ni scripts de otros juegos.
DataStore `IslaPrismaV1` con reintentos (sin publicar, la sesión sigue sin
guardado). Git local: `main` = prototipo, `sistema-detalle-v02` = v0.2; GitHub
privado pendiente de sesión, nada subido. Solo se une a `main` lo probado en Studio.

## Notas de versión v0.2

- Mapa detallado: más árboles/palmeras/rocas/arbustos, cristales decorativos,
  14 antorchas con luz, iluminación y letreros de zona y precios.
- HUD propio: monedas, cristales cargados y valor, costos de mejora y objetivo.
- Tutorial guiado por objetivo: recoger → entregar → comprar velocidad.
- Mochila capacidad 1→2 (250) →3 (600); el peso se suma y frena más.
- Cristales raros x5: 12% al reaparecer, dorados, más grandes y marcados.
- Guardado seguro con DataStore (pcall + reintentos); sin publicar no rompe.
