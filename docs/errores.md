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
