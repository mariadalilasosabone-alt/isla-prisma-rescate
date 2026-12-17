# Isla Prisma: Rescate de Cristales v0.7 (lobby primero)

Idea aprobada por Santiago («elije tu el mejor» y «haz lo que tienes que
hacer»). Santiago abrió la v0.3 en Studio y dijo «esta horrible»: bloques
planos de colores. La v0.4 (rama `sistema-visual-v04`) rehace todo lo visual
y amplía el mundo con actividades, sin tocar la jugabilidad v0.3. Falta su
prueba en Studio antes de unir a `main` o publicar. Repo público:
https://github.com/mariadalilasosabone-alt/isla-prisma-rescate
Ver `PLAN.md` e `docs/investigacion.md`.

## Cómo probarlo

1. En Roblox Studio: **Archivo > Abrir desde archivo** y elige
   `Isla-Prisma-Lobby-v6.rbxlx` para ver el lobby (ultradetalle v6), o `Isla-Prisma-v0.7.rbxlx` para el mundo completo (en Descargas o donde lo guardes).
2. Pulsa **Play**. Apareces en la isla base.
3. Cruza el puente a la **Playa**, toca un cristal para cargarlo y llévalo al
   **altar** (letrero "ENTREGA CRISTALES") para ganar monedas.
4. Con 50 monedas, pisa el pad naranja **VELOCIDAD +2**.
5. Prueba el **Bosque** (30) y el **Volcán** (80): el centinela te persigue si
   cargas un cristal de su zona; si te atrapa, lo pierdes. La lava mata.
6. Sigue hasta la **Cueva** (150) y el **Cielo** (300): necesitas velocidad
   comprada para escapar de sus centinelas.
7. Espera la **Lluvia de cristales** (primera a los 90 s): entregar durante
   el evento paga el doble. El altar también paga ingreso pasivo por minuto
   según tus entregas (se ve en el HUD).
8. **Actividades del mundo gigante:** Puerto de Pesca al sur de la Playa
   (pisa el pad, espera el aviso y pisa otra vez), Isla de la Carrera al
   norte del Bosque (8 anillos en orden contra el reloj), Mirador y Tobogán
   al sur del Bosque, Campo de Tiro de Luz al norte del Volcán (clic en las
   dianas), cofres escondidos, trampolines y **misión diaria** en el HUD
   (reclama 150 en el pad verde de la base).
9. Revisa la consola con **F9**: no debería salir ningún error rojo.

Si prefieres partir de un lugar vacío: crea un Script en ServerScriptService,
pega el contenido de `Isla-Prisma-v0.4.lua` y pulsa Play (el script crea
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
- `tools/generar_prototipo.py` / `generar_v02.py` / `generar_v03.py` / `generar_v04.py` — regeneran
  el `.rbxlx` y el `.lua` de cada versión desde la misma lista de partes.
- `.github/workflows/pruebas.yml` — Actions: sintaxis Luau y generadores.

## Reglas

Sin claves ni tokens en archivos. Sin assets, mapas ni scripts de otros juegos.
DataStore `IslaPrismaV1` con reintentos (sin publicar, la sesión sigue sin
guardado). GitHub público: `main` = prototipo, `sistema-detalle-v02` = v0.2,
`sistema-v03` = v0.3. Solo se une a `main` lo probado en Studio.

## Notas de versión v0.2

- Mapa detallado: más árboles/palmeras/rocas/arbustos, cristales decorativos,
  14 antorchas con luz, iluminación y letreros de zona y precios.
- HUD propio: monedas, cristales cargados y valor, costos de mejora y objetivo.
- Tutorial guiado por objetivo: recoger → entregar → comprar velocidad.
- Mochila capacidad 1→2 (250) →3 (600); el peso se suma y frena más.
- Cristales raros x5: 12% al reaparecer, dorados, más grandes y marcados.
- Guardado seguro con DataStore (pcall + reintentos); sin publicar no rompe.

## Notas de versión v0.3

- Zonas nuevas tras el Volcán: **Cueva** (cristal 150) y **Cielo** (300), con
  puentes en escalón, decoración propia y centinelas balanceados (escapar
  exige velocidad comprada: nivel 3+ en Cueva, nivel 5+ en Cielo).
- **Ingreso pasivo del altar:** 1 moneda/min por cada 5 entregas, tope
  30/min, pagado por el servidor y visible en el HUD.
- **Evento Lluvia de cristales:** primera a los 90 s y luego cada 5 min;
  durante 45 s las entregas pagan x2, con aviso y cuenta atrás en el HUD.
- HUD con ingreso y evento; objetivos guían a Cueva y Cielo.
- Guardado compatible: el total de ingreso pasivo se guarda y los registros
  v0.2 sin ese campo cargan con 0.
- GitHub Actions revisa sintaxis Luau y generadores en cada push; issues
  #1-#6 registran prueba en Studio, balance y sistemas nuevos.

## Notas de version v0.7

- Santiago mostro `xd.rbxl` («mira haci debes hacerlo»): se replican sus
  tecnicas (relieve, follaje denso de piezas pequenas, cabanas de tablones
  con muebles, antorchas con fuego, carteles, iluminacion con atmosfera)
  con modelos propios, sin copiar assets ni scripts.
- Lobby primero: `Isla-Prisma-Lobby.rbxlx` jugable con spawn, plaza,
  templo, tiendas, cabanas amuebladas, puestos, zona de construccion y
  5 cofres de herramientas.
- Mundo completo v0.7 sobre la base v0.6 (10 islas, ~4956x4856 studs):
  capa de detalle propia en las 11 zonas y 22 cofres de herramientas
  validados por el servidor. Rama `sistema-v07`, sin unir a main hasta la
  prueba en Studio.
