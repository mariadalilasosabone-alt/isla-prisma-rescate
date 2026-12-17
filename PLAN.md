# PLAN — Isla Prisma: Rescate de Cristales (nombre provisional)

> Estado: **idea aprobada**. Santiago dijo «elije tu el mejor» (2026-12-17) y
> Muse eligió **Isla Prisma: Rescate de Cristales**: es el patrón más fuerte de la
> investigación (bucle cargar→entregar→mejorar de los juegos de simulación que
> dominan), el prototipo ya existe y es viable de construir y balancear sin equipo.
> v0.2 detallada en rama `sistema-detalle-v02`, ya subida al GitHub público
> https://github.com/mariadalilasosabone-alt/isla-prisma-rescate (público por
> decisión de Santiago). Santiago dijo «haz lo que tienes que hacer»:
> se sigue con la v0.3 en rama `sistema-v03` (Actions, issues, zonas Cueva y
> Cielo, ingreso pasivo, evento Lluvia de cristales). La v0.2 aún NO está
> probada en Studio: nada se une a `main` ni se publica en Roblox hasta que
> Santiago la pruebe y la consola salga limpia.
> Santiago abrió la v0.3 en Studio (2026-12-17) y dijo «esta horrible»: se ve
> como bloques planos de colores. Tiene razón: el detalle v0.2/v0.3 fue
> insuficiente. La v0.4 (rama `sistema-visual-v04`) es un rediseño visual
> ultra detallado sin tocar la jugabilidad: islas orgánicas con materiales
> reales, zonas con identidad, templo-altar, puentes con barandas, iluminación
> cinematográfica, cristales-gema, centinelas con modelo propio y HUD bonito.
> Sin unir a `main` ni publicar hasta que Santiago pruebe y apruebe.

## 1. Objetivo en una frase

Recoger cristales en zonas cada vez más peligrosas, cargarlos hasta el altar
esquivando centinelas y gastar las monedas en velocidad para llegar más lejos.

## 2. Qué está de moda y patrón a adaptar (sin copiar)

Investigación completa en `docs/investigacion.md` (2026-12-17). Dominan simulación,
RPG, roleplay y supervivencia. Patrón adaptado: bucle corto cargar→entregar→mejorar,
una estadística puerta (velocidad), zonas por nivel de riesgo, colección con rareza
e ingreso pasivo futuro. No se copian nombres, mapas, mascotas, huevos, personajes,
UI ni scripts de Steal An Egg, Snipe For Animals, Anime Pixel Legends ni ningún otro.

## 3. Sistemas

- **Mapa:** isla base con spawn, altar y tienda; puentes a Playa, Bosque y Volcán.
  v0.2: decoración propia por código (árboles, palmeras, rocas, arbustos,
  cristales decorativos, 14 antorchas con luz), iluminación cuidada y letreros
  de zona/precios. Generadores: `tools/generar_prototipo.py` y `tools/generar_v02.py`.
  v0.3 (rama `sistema-v03`): dos zonas nuevas tras el Volcán, **Cueva** (cristal
  150, centinela propio) y **Cielo** (cristal 300, centinela propio), con puentes
  en escalón de 1 stud y decoración propia; generador `tools/generar_v03.py`.
- **Personajes:** avatar normal del jugador; centinelas como partes con luz propia
  (sin assets de terceros). Futuro: centinelas con modelo propio simple.
- **Mecánicas:** recoger cristal (1 a la vez), cargarlo con penalización de velocidad
  según peso, entregarlo en el altar, centinela que persigue al cargador de su zona
  y le quita el cristal si lo atrapa, lava que mata, rescate si caes al vacío.
  El servidor valida valores, costos, distancias y tiempos (debounce).
- **Economía:** monedas por entrega (10/30/80; v0.3 Cueva 150, Cielo 300),
  velocidad nivel 1-10 con costo 50×(nivel+1). v0.2: mochila capacidad 1→2
  (250) →3 (600) y cristales raros x5 (12% al reaparecer, dorados y marcados).
  v0.3: **ingreso pasivo del altar** (monedas por minuto según entregas
  totales, con tope, lo paga el servidor) y evento temporal **«Lluvia de
  cristales»** (entregas x2 durante el evento, aviso en HUD). Futuro:
  cosméticos. Sin Robux hasta que el juego esté probado y publicado con
  reglas claras.
- **UI:** v0.2 HUD propio en StarterGui (`HudCliente`): monedas, cristales
  cargados/valor, costos de velocidad y mochila, objetivo del tutorial;
  anchos por escala para móvil. v0.3: ingreso pasivo por minuto, aviso del
  evento con cuenta atrás y objetivos hacia Cueva/Cielo. Solo muestra datos
  del servidor.
- **Sonidos:** ninguno todavía (sin licencias dudosas). Futuro: sonidos propios o
  con licencia clara registrada en `assets/`.
- **Guardado:** v0.2 DataStore `IslaPrismaV1` con pcall y 3 reintentos: carga al
  entrar, guarda al salir, al cerrar y cada 120 s. Si falla o el lugar no está
  publicado, la sesión sigue sin guardado y avisa en consola. v0.3 añade el
  total ganado por ingreso pasivo con compatibilidad hacia atrás (registros
  v0.2 sin ese campo cargan con 0). Falta probarlo saliendo y entrando en un
  lugar publicado.

## 4. Orden de construcción

1. ✅ Investigación y plan (este archivo + `docs/investigacion.md`).
2. ✅ Prototipo jugable de la mecánica principal (`.rbxlx` + `.lua` en your_files).
3. ✅ **Aprobación de Santiago**: «elije tu el mejor» → Isla Prisma.
4. ⏳ Prueba en Studio por Santiago (abrir, Play, consola, móvil, 2 jugadores).
5. ✅ GitHub público con `main` (prototipo) y `sistema-detalle-v02` (v0.2)
   subidas: https://github.com/mariadalilasosabone-alt/isla-prisma-rescate.
   Se une a `main` solo probado en Studio.
6. ✅ Capas v0.2: mapa detallado, HUD, tutorial por objetivo, mochila,
   cristales raros, DataStore seguro.
7. v0.3 en rama `sistema-v03`: GitHub Actions (sintaxis Luau + generadores),
   issues de prueba/balance/sistemas, zonas Cueva y Cielo, ingreso pasivo,
   evento Lluvia de cristales, HUD y guardado compatibles. Sin unir a `main`
   ni publicar hasta la prueba en Studio de Santiago.
8. v0.4 visual en rama `sistema-visual-v04`: rediseño completo del mapa y HUD
   (meta < 1500 partes, luces moderadas) manteniendo intactas mecánicas,
   economía, DataStore, evento e ingreso pasivo de la v0.3.
9. Futuro: sonidos con licencia, cosméticos, icono y publicación de prueba.
10. Publicación privada/de prueba → correcciones → público, con icono propio,
   descripción honesta y notas por versión (v0.1, v0.2...).

## 5. Cómo se prueba cada parte

- **Aquí (sin Studio):** XML del `.rbxlx` bien formado, items/referents únicos,
  Luau compila, script del `.rbxlx` idéntico al `.lua` y al de `src/`, revisión de
  lógica y balance (ver `docs/errores.md`).
- **En Studio (Santiago):** abrir el `.rbxlx`, Play, recoger/entregar en las 3 zonas,
  dejarse atrapar por un centinela, comprar velocidad, consola (F9) sin errores,
  probar con 2 jugadores (Team Test) y en móvil (controles táctiles y rendimiento).
- **Antes de unir a `main` o publicar:** prueba en Studio sin errores de consola.

## 6. Riesgos y cobertura

- **Que se parezca a un juego famoso:** tema, nombres, mapa y reglas propios;
  patrón general sí, clon no. Revisar antes de publicar.
- **Balance injusto:** centinela más lento que el jugador sin carga y radio limitado
  a su zona; ajustar con datos de la prueba real.
- **Rendimiento en PC/móvil modesto:** pocos scripts, bucles siempre con `task.wait`,
  sin assets pesados.
- **Exploits:** el servidor manda en valores, costos y distancias; el cliente no
  decide monedas ni velocidad.
- **Pérdida de progreso:** DataStore solo en el juego completo, con pcall/reintentos
  y prueba de salir/entrar antes de publicar.
- **Secretos:** ninguna clave, token o contraseña en el repo ni en estos archivos.

## Visión de mundo supergigante (pedido de Santiago, 2026-12-17)

Santiago quiere ultra detalles, mundo supergigante y muchas actividades.
Se construye por fases para no romper rendimiento ni entregar sin probar:

- **Fase v0.4 (esta entrega):** eje principal de 6 zonas rediseñado + islas
  laterales conectadas por puentes (Puerto de Pesca al sur, Isla de la
  Carrera al norte, Mirador y Tobogán al sur del Bosque, Campo de Tiro al
  norte del Volcán) y actividades jugables con recompensa validada por el
  servidor: carrera de anillos con cronómetro, pesca de cristales, tiro al
  blanco de luz, 8 cofres escondidos, misión diaria, trampolines y tobogán.
  Meta de rendimiento: menos de 1500 partes y luces moderadas.
- **Fase v0.5:** segundo eje de zonas (Desierto, Nieve, Pantano, Ciudad
  flotante) con sus cristales/centinelas, mascotas decorativas propias y
  tienda de cosméticos con monedas del juego.
- **Fase v0.6:** minijuegos cooperativos (defender el altar, contrarreloj por
  equipos), clima dinámico, ciclo día/noche y eventos semanales.
- **Fase v1.0:** publicación de prueba, métricas y balance con datos reales.
  Nada se une a `main` ni se publica sin la prueba en Studio de Santiago.

## v0.7 — Fusión v0.6 + lección de Santiago (2026-12-17)

Santiago subió `xd.rbxl` y dijo «mira haci debes hacerlo»: terreno con
relieve, follaje denso, cabañas/construcciones detalladas, carteles claros y
cofres de herramientas jugables. Licencia de ese archivo no clara: se aprende
el estilo, NO se copian assets, modelos ni scripts; todo se construye propio.

Base: la v0.6 hecha con el megaprompt ULTRA (mundo ~4956x4856 studs, 10
islas + templo, 11101 partes, StreamingEnabled, 10 scripts que compilan,
AudioIds en cero). v0.7 añade encima, con generador propio
`tools/generar_v07.py`:
- Relieve por isla con capas orgánicas de partes/wedges (colinas,
  acantilados, playas suaves). Limitación: el Terrain voxel no se genera de
  forma fiable en un .rbxlx por código; se simula con mallas en capas.
- Follaje denso propio por bioma, construcciones estilo cabaña propias
  (casas de rescatistas, faro, muelles, zona de construcción/tutorial) y
  carteles con texto claro.
- Cofres de herramientas propios con servidor validando: linterna, bobina
  de velocidad, capa de invisibilidad temporal, teletransporte corto y
  luciérnagas que iluminan.
- Se mantienen esencia y sistemas v0.6 (guardianes, economía, expediciones,
  eclipse, vida, DataStore, HUD, streaming). Rama `sistema-v07`, sin unir a
  `main` ni publicar hasta la prueba en Studio de Santiago.

## Lobby v2 — corrección tras la captura de Santiago (2026-12-17)

Santiago probó el lobby v1 en Studio y dijo: «oye que buen comienzo pero te
falta vastnte». En su captura: isla circular, plaza de anillos, suelo
gris-azulado plano y vacío, árboles como bolas verdes, cabañas de tablones
desordenadas, follaje escaso y disperso, templo poco imponente y colores
apagados. Tiene razón.

Lobby v2 (rama `sistema-lobby-v2`, generador `tools/generar_lobby_v2.py`),
solo el lobby, ultrarrealista estilo xd.rbxl con modelos propios:
- Suelo vivo: hierba verde con variación de tonos y parches, caminos de
  piedra/tierra desde spawn a templo/tiendas/cofres, playa de arena y agua
  con espuma. Nada de disco gris plano.
- Relieve real con función de altura: colinas, desniveles, acantilados con
  rocas y plaza integrada al terreno.
- Árboles con tronco, ramas y copas de muchas piezas en capas y tonos;
  prohibido el árbol-bola. Follaje denso con rendimiento cuidado.
- Cabañas ordenadas: tablones alineados con vigas, techo a dos aguas con
  tejas por filas, ventanas cálidas, porche, chimenea con humo e interior.
- Templo imponente: escalinata ancha, columnas, arco, Cristal Madre grande
  con luz/partículas, estatuas de piedra y antorchas.
- Props y vida: mercado, bancos, farolas, cercas, carteles, barriles,
  cajas, carretas, zona de construcción y cofres visibles.
- Luz cálida de atardecer. Se mantiene la jugabilidad: spawn, 5 cofres
  validados por servidor y tutorial con carteles.
Sin unir a `main` ni publicar hasta el veredicto visual de Santiago.

## Lobby v3 — árboles ultrarrealistas y agua con olas (2026-12-17)

Santiago aprobó el Lobby v2 y pidió árboles ultrarrealistas y agua con
olas «como shader de Minecraft». Rama `sistema-lobby-v3`, generador
`tools/generar_lobby_v3.py`, modelos propios:
- Especies: roble, pino, arce otoñal, palmera, sauce, frutal y joven,
  con tronco curvo único, raíces, musgo, ramas bifurcadas y copa por
  racimos con luz/sombra y huecos; caídos, tocones con anillos y hojas
  cayendo con partículas suaves.
- Agua shader en el cliente (`AguaShader.client.lua`): superficie por
  baldosas con olas de senos en capas, color por profundidad, espuma de
  orilla animada y cáusticas sobre la arena sumergida.
- Rendimiento cuidado: 15.662 items, 45 luces, streaming 320; falta
  veredicto y prueba de rendimiento de Santiago en Studio.

## Lobby v4 — hojas-tarjeta sin círculos y brillo dorado (2026-12-17)

Santiago mandó 8 imágenes de referencia (bosque realista, árbol de hojas
densas, hierba con briznas, luz dorada) y dijo: «haz que se vea como el
brillo de la imagen haci y que los arboles no tenga absolutamente nada
de circulos». Rama `sistema-lobby-v4`, generador
`tools/generar_lobby_v4.py`, modelos propios:
- Cero esferas en todo el lobby (verificado por código: Ball = 0).
  Copas de tarjetas de hojas finas rotadas en muchos ángulos, con
  transparencia suave, silueta irregular y huecos de luz; pinos con
  agujas-tarjeta por niveles, sauce con tarjetas verticales, palmera
  con foliolos, helechos arqueados, hierba alta con briznas y flores
  de pétalos cruzados.
- Brillo como las referencias: Lighting Future, ClockTime 17.35,
  Bloom y SunRays más fuertes, Atmosphere con niebla cálida y glare,
  ColorCorrection saturada con tinte cálido, niebla dorada entre
  árboles y sombras suaves.
- Se mantiene: terreno, cabañas, templo, mercado, agua shader con
  olas, 5 cofres, spawn y tutorial. 15.435 items / 15.341 partes
  (menos que la v3), 45 luces, streaming 320.
- Falta veredicto de Santiago en Studio y rendimiento en su PC/móvil.
  Sin unir a `main` ni publicar.

## Lobby v6 — ultradetalle con propósito (2026-12-17)

Santiago probó el Lobby v5 con captura de la plaza y dijo: «le falta
mas detalles para puros cuadros sin sentido». En la captura: plaza de
anillos planos, fuente como disco turquesa, templo lavado en blanco
por exceso de brillo, bancos/mesas como tablas simples, rocas sueltas
que parecen flotar, árboles todavía de cubos, cofres y farolas simples.

Lobby v6 (rama `sistema-lobby-v6`, generador `tools/generar_lobby_v6.py`
desde el v5), pasada de detalle donde cada pieza tiene función:
- Plaza de adoquines con juntas y variación, anillos con mosaico y
  gemas incrustadas, bordes/escalones con moldura, drenajes y hojas
  caídas; fuente de dos niveles con borde tallado, chorros en arco con
  partículas, espuma y gema sobre pedestal.
- Templo sin lavado: menos exposición/bloom, piedra con juntas y
  tonos, columnas con estrías y capiteles, estatuas con forma,
  escalinata con alfombra de piedra, antorchas con llama y humo,
  vitral con marco completo.
- Bancos, mesas y puestos con listones, patas, respaldo, mercancía
  (frutas, cristales, frascos, telas), toldos con flecos y postes;
  farolas trabajadas con halo; cofres con tapa, bisagras, cerradura,
  gema y pedestal con inscripción.
- Rocas apoyadas con musgo y sombra de contacto; caminos con borde
  de piedras e hierba entre juntas; árboles con hojas más pequeñas y
  densas en racimos al final de ramas, corteza por segmentos, raíces
  y enredaderas, sin leerse como cubos.
- Cabañas/mercado: ventanas con marco y cortinas, macetas con
  flores, letreros legibles, barriles con aros, cajas con tapa,
  carretas con ruedas de radios; vida: mariposas/polen, pájaros en
  tejados, hojas cayendo y humo de chimeneas.
- Se mantiene: Ball = 0, árboles sin círculos, sombras marcadas,
  brillo cálido sin lavar, agua shader, 5 cofres, streaming y
  rendimiento para PC 8 GB/móvil. Sin unir a `main` ni publicar
  hasta el veredicto de Santiago en Studio.
