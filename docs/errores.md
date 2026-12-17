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
