# Errores, pruebas y pendientes

## Probado aquí (2026-12-17, sin Studio)

- ✅ XML del `.rbxlx` bien formado: 46 items, referents únicos.
- ✅ Script dentro del `.rbxlx` idéntico a `Prototipo-Isla-Prisma.lua` y a
  `src/ServerScriptService/PrototipoServidor.server.lua`.
- ✅ Luau compila con `/tmp/luau-test/luau-compile` (sin errores de sintaxis).
- ✅ Mapa: 34 partes propias, 9 cristales (3 por zona), 2 centinelas, spawn,
  altar y pad de velocidad presentes.
- ✅ Geometría: puentes unen base→Playa→Bosque→Volcán sin huecos; escalones de
  1 stud entre plataformas; superficies a y=1/3/5.
- ✅ Sin DataStore, sin sonidos, sin assets de terceros, sin claves en archivos.
- ✅ Bucles: los 2 bucles del script (centinelas y rescate por caída) usan
  `task.wait`; no hay bucles sin pausa.
- ✅ Debounce: altar y pad de velocidad con espera de 1 s por jugador; cristal
  marcado como tomado en el servidor; validación de distancia al recoger (≤12).

## Encontrado y corregido

- **Balance de centinelas:** al principio el centinela del Bosque iba a 13 y el del
  Volcán a 16, más rápido que el jugador cargando (12 y 10): captura segura y
  frustrante. Corregido a 11.5 y 12, con radio limitado a 36 (su zona), para que
  escapar sea posible y comprar velocidad se note.
- **Conteo de cristales en la prueba:** el primer conteo incluía la carpeta
  "Cristales"; el mapa real tiene 9 cristales jugables + el cristal decorativo
  del altar. Sin cambio en el juego, solo en la lectura de la prueba.

## Solo puede probar Santiago en Studio

1. Abrir `Prototipo-Isla-Prisma.rbxlx` y pulsar Play sin errores.
2. Recoger un cristal en cada zona, cargarlo (se ve sobre la cabeza, caminas más
   lento) y entregarlo en el altar: monedas y entregas suben en leaderstats.
3. Que el centinela persiga solo cuando cargas un cristal de su zona, te quite el
   cristal al atraparte y vuelva a su sitio.
4. Comprar velocidad con 50 monedas y notar la diferencia; sin monedas, no compra.
5. Lava del Volcán mata y reapareces en el spawn; caer al océano te devuelve.
6. Consola (F9) sin errores rojos durante todo lo anterior.
7. Móvil: controles táctiles, letreros legibles y rendimiento.
8. Dos jugadores (Team Test): cada uno con sus monedas y su cristal.

Si algo falla, anotar aquí el error exacto de la consola y en qué paso pasó.

## v0.2 detallada (2026-12-17, rama sistema-detalle-v02)

### Probado aquí (sin Studio)

- ✅ XML válido: 100 items, 100 referents únicos (85 Part, 1 SpawnLocation,
  StarterGui con LocalScript HUD, ServerScriptService con Script).
- ✅ Script servidor del `.rbxlx` idéntico a `Isla-Prisma-v0.2.lua` y a
  `src/ServerScriptService/IslaPrismaServidor.server.lua`; HUD del `.rbxlx`
  idéntico a `src/StarterGui/HudCliente.client.lua` y embebido en el servidor
  para el respaldo de pegar en lugar vacío.
- ✅ Luau compila servidor y HUD con luau-compile oficial (descargado de nuevo
  a /tmp/luau-test; la copia anterior ya no estaba).
- ✅ Mapa: 86 partes propias, 9 cristales jugables, 14 antorchas con luz en
  tiempo de ejecución, decoración por zona, pad de mochila, iluminación en XML
  y reforzada por el servidor.
- ✅ Lógica: mochila valida capacidad/costo en servidor, peso y valor se suman,
  centinela persigue si llevas cristal de su zona, raro x5 solo lo decide el
  servidor al reaparecer, debounce en pads/altar, bucles con task.wait.
- ✅ DataStore: pcall con 3 reintentos, no guarda si la carga falló (no pisa
  datos), lugar sin publicar (PlaceId 0) avisa y sigue sin guardado.

### Encontrado y corregido en v0.2

- El cristal raro cambiaba el tamaño y al volver a normal quedaba fijo en 2.8
  para todas las zonas; ahora cada cristal recupera su tamaño original.
- El HUD usaba anchos fijos en píxeles (objetivo de 520) que desbordaban en
  móvil; ahora usa anchos por escala.

### Balance a vigilar en la prueba real

- Mochila llena de Volcán (peso 9) deja la velocidad en el mínimo 6 y el
  centinela (12) atrapa fácil: es el riesgo de la recompensa, pero si frustra
  se baja el peso o se sube el mínimo.
- Mochila nivel 2 cuesta 250 (≈9 entregas de Bosque) y nivel 3 cuesta 600.

### Solo puede probar Santiago en Studio (v0.2)

1. Abrir `Isla-Prisma-v0.2.rbxlx`, Play, y consola F9 sin errores rojos
   (un aviso de guardado desactivado sin publicar es normal).
2. HUD visible: monedas, cristales 0/1, costos y objetivo; objetivo avanza
   recoger → entregar → comprar velocidad.
3. Recoger/entregar en Playa, Bosque y Volcán; centinela persigue y quita la
   carga; lava mata; caer al océano devuelve a la base.
4. Comprar velocidad (50) y, con 250, mochila: cargar 2 cristales a la vez,
   entregar ambos juntos y notar más peso.
5. Esperar un cristal raro dorado x5 (12% al reaparecer) y entregarlo.
6. Guardado: publicar el lugar en privado, activar acceso API en Studio,
   salir y entrar: monedas/entregas/velocidad/mochila se mantienen.
7. Móvil: HUD legible sin tapar controles y rendimiento fluido.
8. Dos jugadores (Team Test): datos, carga y HUD separados por jugador.

## v0.3 (2026-12-17, rama sistema-v03)

### Probado aquí (sin Studio)

- ✅ XML válido: 138 items, referents únicos; 15 cristales jugables
  (3 por zona: Playa, Bosque, Volcán, Cueva, Cielo) y 4 centinelas.
- ✅ Script servidor del `.rbxlx` idéntico a `Isla-Prisma-v0.3.lua` y a
  `src/ServerScriptService/IslaPrismaServidor.server.lua`; HUD idéntico a
  `src/StarterGui/HudCliente.client.lua` y embebido en el servidor.
- ✅ Luau compila servidor y HUD con luau-compile oficial.
- ✅ Geometría: cadena Base→Playa→Bosque→Volcán→Cueva→Cielo sin huecos,
  escalones de 1 stud entre plataformas; océano alargado bajo el mapa nuevo.
- ✅ Balance calculado: cargando 1 cristal, Cueva se escapa con velocidad
  nivel 3+ (16 contra centinela 12) y Cielo con nivel 5+ (18 contra 12.5);
  sin mejoras te atrapan, que es la puerta de progresión buscada.
- ✅ Ingreso pasivo: 1/min por cada 5 entregas, tope 30/min, solo lo paga el
  servidor; evento Lluvia x2 lo decide el servidor al entregar.
- ✅ Guardado compatible: `ingresoTotal` nuevo con defecto 0 si el registro
  es de la v0.2; sigue sin guardar si la carga falló.

### Encontrado y corregido en v0.3

- El aviso del evento en el HUD se solapaba con la caja de mejoras en
  pantallas estrechas; reducido y movido a la franja central.
- El océano del prototipo terminaba antes de las zonas nuevas; alargado.

### Pendiente externo

- GitHub Actions: el workflow `.github/workflows/pruebas.yml` está escrito y
  probado en local, pero el token de gh no tiene permiso `workflow` y GitHub
  rechazó subirlo. Falta que Santiago autorice ese permiso
  (`gh auth refresh -h github.com -s workflow`) para subirlo y verlo correr.
- Issues #1-#6 creados en GitHub; ninguno se cierra sin prueba en Studio.

### Solo puede probar Santiago en Studio (v0.3)

1. Abrir `Isla-Prisma-v0.3.rbxlx`, Play, F9 sin errores rojos.
2. Caminar hasta Cueva y Cielo sin caer; recoger/entregar 150 y 300.
3. Centinelas de Cueva/Cielo persiguen y quitan la carga; con velocidad
   nivel 3+/5+ se les escapa.
4. Ingreso pasivo: tras 5+ entregas, esperar 1 minuto y ver el pago y el
   «Altar: +N/min» del HUD.
5. Lluvia de cristales a los 90 s: aviso con cuenta atrás y entrega x2.
6. HUD en móvil sin solapes; 2 jugadores con datos separados; salir/entrar
   con el lugar publicado para el guardado.

## v0.4 visual y mundo gigante (2026-12-17)

### Fallo reconocido
- Santiago abrió `Isla-Prisma-v0.3.rbxlx` en Studio, mandó captura y dijo
  «esta horrible». Correcto: plataformas rectangulares SmoothPlastic,
  cristales como bolas y decoración mínima. El «detalle» v0.2/v0.3 no era
  detalle visual real.

### Qué cambió
- Islas orgánicas en capas (superficie, borde, cono de roca, espuma) con
  materiales reales: Grass, Sand, Rock, Slate, Basalt, WoodPlanks,
  Cobblestone, Marble, Neon, Glass, Fabric.
- Zonas con identidad: palmeras curvas y sombrillas, bosque con hongos y
  niebla, volcán con cráter/ríos de lava/ceniza, cueva con arco de rocas y
  estalactitas, cielo flotante con nubes y arco.
- Altar-templo (escalinata, columnas, arco, techo, cristal gigante que
  flota y gira), puestos con toldo a rayas, puentes de tablones con
  barandas y cuerdas, caminos de piedra, farolas y antorchas con fuego.
- Iluminación cinematográfica en el .rbxlx y por código: Atmosphere, Bloom,
  SunRays, ColorCorrection, DepthOfField, Sky, hora dorada y sombras.
- Cristales-gema de cuñas con luz y partículas; centinelas con ojos
  brillantes, anillo y corona soldados al cuerpo.
- HUD con degradados UIGradient, bordes UIStroke e iconos.
- Mundo mucho más grande: 4 islas laterales conectadas (Puerto de Pesca,
  Isla de la Carrera, Mirador/Tobogán, Campo de Tiro) y actividades con
  recompensa validada por el servidor: carrera de 8 anillos con cronómetro,
  pesca de cristales con ventana de tiempo, tiro al blanco con clic y
  enfriamiento, 8+ cofres escondidos una vez por sesión, trampolines y
  misión diaria guardada en DataStore (compatible con registros v0.3).
- Jugabilidad v0.3 intacta: mismas posiciones de cristales/centinelas/pads/
  altar/lava, economía, ingreso pasivo, evento y guardado.

### Probado aquí
- 1311 partes (< 1500), 71 PointLight, 86 emisores de partículas con rate bajo.
- XML válido, referents únicos; Luau compila servidor y HUD; scripts del
  .rbxlx idénticos a .lua y src/; HUD incrustado idéntico.
- Vista previa renderizada con PIL (lateral + cenital) en your_files.
- Corregido en el camino: la cueva se veía como bloque negro gigante y el
  cono del volcán tapaba la zona; reducidos y alejados. Luces recortadas
  de 89 a 71 quitando luz a gemas decorativas menores.

### Solo puede probar Santiago en Studio (v0.4)
1. Abrir `Isla-Prisma-v0.4.rbxlx`, Play, F9 sin errores rojos y rendimiento
   aceptable en su PC de 8 GB y en móvil.
2. Que se vea bonito de verdad: templo, zonas, puentes, hora dorada.
3. Actividades: carrera completa, pesca atrapada y perdida, clic en dianas,
   cofres, trampolines, tobogán y misión diaria reclamada.
4. Jugabilidad anterior intacta: cristales, centinelas, pads, evento,
   ingreso pasivo y guardado saliendo/entando publicado.

## v0.7 — Leccion de Santiago: «mira haci debes hacerlo» (xd.rbxl)

Inspeccionado con Lune en solo lectura: Terrain voxel con Decoration,
materiales Wood/Grass dominantes en paleta apagada, paredes de tablones
segmentados con vigas, follaje de muchas piezas pequenas, muebles
(mesas/sillas/camas/chimenea), antorchas con Fire, cercas, carteles,
Atmosphere/Bloom/SunRays/DepthOfField y solo 16 luces. Licencia no clara:
se replican tecnicas y nivel de acabado con modelos propios; no se copio
ningun asset, modelo ni script.

Limitacion: el Terrain voxel no se genera de forma fiable en un .rbxlx por
codigo; el relieve se simula con capas organicas de partes/wedges,
materiales, luz, niebla y detalle denso.

### Lobby primero (pedido de Santiago)
- `Isla-Prisma-Lobby.rbxlx`: Templo del Alba jugable con spawn, plaza de
  piedra, templo con Cristal Madre, 4 cabanas/tiendas con interior
  amueblado, puestos de mercado, follaje denso, cercas, antorchas con
  fuego, zona de construccion, carteles de tutorial y 5 cofres de
  herramientas (linterna, bobina, capa, teletransporte, luciernagas).
- Probado aqui: 2393 items, referents unicos, 2338 partes, 28 luces,
  14 fuegos, XML valido, script de herramientas compila.
- Falta prueba en Studio: Play, F9, rendimiento y veredicto visual.

### Mundo completo v0.7
- Base v0.6 auditada: 11579 items, 11101 partes, extension ~4956x4856,
  StreamingEnabled, 10 scripts compilan, sin loadstring ni require
  externos; HttpService solo se obtiene en Perfiles (GetAsync es de
  DataStore) y AudioIds en cero.
- Capa propia DetalleV07: relieve, follaje, cabanas/refugios, carteles y
  22 cofres en las 11 zonas; faro y muelle en la Playa; templo extra con
  tutorial y zona de construccion. Total 13966 items, 13550 partes,
  234 luces. Version interna subida a 7.
- Falta prueba en Studio completa antes de unir a main o publicar.

## Lobby v1 — crítica de Santiago: «buen comienzo pero te falta vastnte»

Captura de Studio del lobby v1: suelo gris-azulado plano y vacío, plaza de
anillos pegada sobre un disco, árboles como bolas verdes, cabañas de
tablones desordenadas (rotaciones de techo incorrectas), follaje escaso y
disperso, templo poco imponente y colores apagados por la atmósfera gris.

Corrección en Lobby v2 (`tools/generar_lobby_v2.py`): terreno con función
de altura y hierba verde variada, caminos trazados, árboles con ramas y
copas por capas, cabañas alineadas con techo de tejas por filas, templo
monumental con estatuas, props densos y luz cálida de atardecer.

### Lobby v2 probado aquí
- 7768 items, referents únicos, 7684 partes, 45 PointLight, 12 Fire,
  8 ParticleEmitter y 4 Smoke. XML válido.
- Luau compila: HerramientasServidor y LobbyAmbiente (cristal girando).
- 5 cofres CofreV07_* y 6 carteles CartelV07_* con los nombres que espera
  el servidor; spawn mirando al templo.
- Vista previa cenital + lateral en your_files.
- Falta el veredicto de Santiago en Studio: Play, F9 sin errores rojos,
  rendimiento en su PC de 8 GB y que de verdad se vea al nivel de xd.rbxl.

## Lobby v3 — árboles ultrarrealistas y agua con olas (2026-12-17)

Santiago aprobó el Lobby v2 («si») y pidió: «ahora solo falta que los
arboles deben estar ultra realistas» y «el agua debe estar con olas como
sheider de minecraft».

Follaje de xd.rbxl inspeccionado con Lune (solo lectura): 36 pinos, 26
arces y 7 arbustos, todo Block con material Grass/Wood y paleta apagada
de 3 colores; técnicas aprendidas, assets/scripts no copiados. La v3 va
más lejos que la referencia con modelos propios:

- Árboles por especie (roble, pino, arce otoñal, palmera, sauce, frutal,
  joven) con tronco ahusado curvo e inclinación única, raíces, nudos,
  musgo, ramas que se bifurcan en 2 niveles y copa por racimos de muchas
  piezas pequeñas (oscuro dentro, claro donde da el sol, huecos de luz).
  Variación procedural por árbol, enredaderas, fruta, hojas cayendo con
  partículas de rate bajo, árboles caídos con hongos y tocones con
  anillos de edad.
- Agua tipo shader: 384 baldosas de superficie Glass con color por
  profundidad (turquesa en la orilla a azul profundo), animadas en el
  cliente por `AguaShader.client.lua` con senos en 3 capas e inclinación
  (sin costo de red); 120 espumas de orilla que avanzan y retroceden;
  110 cáusticas Neon translúcidas que brillan sobre la arena sumergida.
  Espuma y cáusticas se actualizan cada 2 cuadros para ahorrar.
- Rendimiento: primer intento 31.616 items (demasiado para PC de 8 GB);
  rebalanceado a 15.662 items / 15.499 partes con piezas de copa más
  grandes y menos árboles (46), luces sin aumentar (45 PointLight) y
  StreamingTargetRadius 320. XML válido, referents únicos, Luau compila
  (HerramientasServidor, LobbyAmbiente, AguaShader).
- Falta prueba de Santiago en Studio: veredicto de árboles y agua,
  F9 sin errores rojos y rendimiento real en su PC/móvil.

## Lobby v4 — «que los arboles no tenga absolutamente nada de circulos» (2026-12-17)

Crítica de Santiago con 8 imágenes de referencia: las copas v3 se veían
como racimos de círculos/esferas y faltaba el brillo cálido de bosque
realista con luz dorada. Causa: la copa v3 usaba piezas Ball.

Corrección v4 (rama `sistema-lobby-v4`, `tools/generar_lobby_v4.py`):
- Hojas-tarjeta: planos finos alargados rotados en yaw/pitch/roll,
  tonos por luz (oscuro dentro, claro al sol), transparencia 0.04-0.16,
  silueta irregular y huecos de luz. Aplica a roble, arce, frutal,
  arbustos, agujas de pino, sauce (verticales) y foliolos de helecho.
- También sin esferas: musgo/nudos como parches planos, fruta/coco/gemas
  como bloques angulares, piñas cilíndricas, rocas angulares, flores de
  pétalos cruzados con tallo, espuma y cáusticas alargadas.
- Hierba alta con briznas finas inclinadas y helechos con frondas
  arqueadas por segmentos, como las referencias.
- Brillo: Technology Future (token 3), Brightness 3.15, ClockTime
  17.35, ExposureCompensation 0.18, Bloom 0.9/38/0.92, SunRays
  0.17/0.72, Atmosphere densidad 0.24 glare 1.35 haze 2.1 cálida,
  ColorCorrection saturación 0.34 contraste 0.14 tinte cálido,
  FogStart 280 / FogEnd 1150 dorado, ShadowSoftness 0.5.
- Evidencia: 15.435 items, referents únicos, 15.341 partes, **Ball = 0
  en todo el archivo** (follaje incluido), 45 PointLight, XML válido,
  Luau compila (AguaShader, HerramientasServidor, LobbyAmbiente),
  5 cofres y 384 baldosas de agua intactos. Primer intento 22.541
  partes; rebalanceado a menos que la v3 (15.499).
- Vista previa sin elipses: tarjetas como rombos y resplandor cálido.
- Falta prueba de Santiago en Studio: árboles sin círculos a ras de
  suelo, brillo dorado, F9 sin errores rojos y rendimiento PC 8 GB.

## Lobby v5 — «hazlo con mas sombras» + «los arboles parecenn bugeados» (2026-12-17)

Santiago probó la v4 con captura: pidió más sombras y árboles más
realistas; las tarjetas se veían triángulos planos desordenados, copas
rotas, un árbol caído raro y suelo en parches tipo tablero. Causas:
tarjetas enormes (hasta ~11 studs) con pitch/roll caóticos (±1.15),
copa con pocas piezas grandes, árboles caídos procedurales y color de
terreno al azar por baldosa.

Corrección v5 (rama `sistema-lobby-v5`, `tools/generar_lobby_v5.py`):
- Sombras: Future + GlobalShadows, ShadowSoftness 0.22 (definidas),
  ClockTime 17.65 (sol bajo, sombras largas), Brightness 3.45,
  EnvironmentDiffuseScale 0.52, Ambient/OutdoorAmbient azulados
  (sombra fresca), contraste 0.24, niebla desde 430 (no lava sombras
  cercanas), Atmosphere densidad 0.17/haze 1.35/glare 1.55.
- CastShadow en 13.536 partes (incluidas tarjetas de hojas); 88
  parches de oclusión falsa azulados alargados al este bajo copas,
  cabañas, templo, plaza, puestos, obra y carretas.
- Árboles: tarjetas ~36% más pequeñas y algo más gruesas, en capas
  casi horizontales orientadas hacia afuera desde la rama (pitch/roll
  suaves), copa en cascara densa con volumen y relleno oscuro, puntas
  de rama con más hojas, agujas de pino más densas, enredadera con
  orientación coherente. Sin árboles caídos (tocones + arbustos).
- Suelo: tonos de hierba cercanos y color por ruido suave continuo
  (sin tablero), baldosas paso 8, material Grass.
- Evidencia: 15.674 items, referents únicos, 15.596 partes, Ball=0,
  45 PointLight, XML válido, Luau compila (AguaShader,
  HerramientasServidor, LobbyAmbiente), 5 cofres y agua intactos.
  Primer intento 35.426 items; rebalanceado a nivel de la v4.
- Falta prueba de Santiago en Studio: sombras largas a ras de suelo,
  árboles sin bug, F9 sin errores rojos, rendimiento PC 8 GB/móvil.

## Lobby v6 — «le falta mas detalles para puros cuadros sin sentido» (2026-12-17)

Santiago probó la v5 con captura de la plaza: anillos planos, fuente
como disco turquesa, templo lavado en blanco por exceso de brillo,
bancos/mesas como tablas simples, rocas que parecían flotar, árboles
todavía de cubos, cofres y farolas simples. Causa: detalle por
cantidad, no por objeto; cada pieza era un bloque sin juntas, marco
ni función visible, y la exposición/bloom lavaban la piedra clara.

Corrección v6 (rama `sistema-lobby-v6`, `tools/generar_lobby_v6.py`):
- Plaza: 245 adoquines por anillos con juntas y variación, gemas
  incrustadas, moldura perimetral por bloques, mosaico de pétalos,
  drenajes con rejilla y 90 hojas/pétalos caídos. Fuente de dos
  niveles: 36 bloques tallados con relieve, espuma, 8 chorros en
  arco con partículas y boquillas de latón, chorro central, gema
  sobre pedestal y reflejo suave.
- Templo sin lavado: Brightness 3.45→2.95, exposición 0.22→0.02,
  Bloom 0.9→0.5 con umbral 1.08, glare menor, piedra más oscura con
  hiladas/juntas, columnas con estrías, alfombra de piedra con
  borde dorado, vitral con marco/arco/cristales de colores,
  estatuas con rostro, corona de puntas, brazos articulados y
  pedestal inscrito, antorchas con copa, llama y humo.
- Muebles y mercado con función: bancos de listones con patas de
  hierro/cojín/libro, mesas con mantel/jarra/frutas, puestos con
  flecos, letrero legible, bandejas, frascos con tapa, rollos de
  tela y balanza; farolas con jaula, anillos y halo; cofres con
  bisagras, remaches, ojo de cerradura, asas e inscripción;
  barriles con duelas/tapa, cajas con tapa/listones/asa, carretas
  con ruedas de radios.
- Rocas hundidas con hombro, musgo, piedritas al pie y sombra de
  contacto (nada flotando); caminos con junta, hierba entre losas y
  borde de piedras; árboles con hojas más pequeñas (×0.5) y densas
  en racimos al final de ramas; cabañas con cortinas, macetas con
  flores y letrero; vida: 14 mariposas, polen y pájaros en tejados.
- Evidencia: 18.327 items, referents únicos, 18.184 partes
  registradas (primer intento 21.751, rebalanceado), Ball = 0,
  45 PointLight sin aumentar, 15.548 partes con CastShadow, XML
  válido, Luau compila (AguaShader, HerramientasServidor,
  LobbyAmbiente), 5 cofres y agua shader intactos (384 baldosas,
  120 espumas, 110 cáusticas), streaming 320.
- Falta prueba de Santiago en Studio: detalle a ras de suelo en
  plaza/fuente/templo, F9 sin errores rojos, cofres, y rendimiento
  en su PC de 8 GB/móvil (18,2k partes: vigilar).
