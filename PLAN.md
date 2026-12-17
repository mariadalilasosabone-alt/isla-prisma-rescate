# PLAN — Isla Prisma: Rescate de Cristales (nombre provisional)

> Estado: **idea aprobada**. Santiago dijo «elije tu el mejor» (2026-12-17) y
> Muse eligió **Isla Prisma: Rescate de Cristales**: es el patrón más fuerte de la
> investigación (bucle cargar→entregar→mejorar de los juegos de simulación que
> dominan), el prototipo ya existe y es viable de construir y balancear sin equipo.
> Siguiente: capas de detalle v0.2 en rama, repo GitHub privado y prueba en Studio
> por Santiago antes de unir a `main` o publicar.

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
  Todo con partes propias generadas por código (`tools/generar_prototipo.py`).
  Futuro: 2 zonas más (Cueva, Cielo) solo si el prototipo divierte.
- **Personajes:** avatar normal del jugador; centinelas como partes con luz propia
  (sin assets de terceros). Futuro: centinelas con modelo propio simple.
- **Mecánicas:** recoger cristal (1 a la vez), cargarlo con penalización de velocidad
  según peso, entregarlo en el altar, centinela que persigue al cargador de su zona
  y le quita el cristal si lo atrapa, lava que mata, rescate si caes al vacío.
  El servidor valida valores, costos, distancias y tiempos (debounce).
- **Economía:** monedas por entrega (10/30/80), velocidad nivel 1-10 con costo
  50×(nivel+1). Futuro: mochila, ingreso pasivo del altar, cosméticos. Sin Robux
  hasta que el juego esté probado y publicado con reglas claras.
- **UI:** prototipo solo leaderstats (Monedas, Entregas, Velocidad) y letreros
  flotantes. Futuro: HUD propio con monedas, cristal cargado y costo de mejora.
- **Sonidos:** ninguno todavía (sin licencias dudosas). Futuro: sonidos propios o
  con licencia clara registrada en `assets/`.
- **Guardado:** sin DataStore en el prototipo. Futuro: DataStore con pcall y
  reintentos, probado saliendo y entrando; en Studio sin publicar puede fallar.

## 4. Orden de construcción

1. ✅ Investigación y plan (este archivo + `docs/investigacion.md`).
2. ✅ Prototipo jugable de la mecánica principal (`.rbxlx` + `.lua` en your_files).
3. ⏳ **Aprobación de Santiago**: idea sí/no o alternativa; nombre definitivo.
4. ⏳ Prueba del prototipo en Studio por Santiago (abrir, Play, consola, móvil).
5. Repo GitHub privado `isla-prisma-rescate` (nombre provisional) con esta estructura;
   `main` siempre funciona; sistema nuevo en rama, se une solo probado en Studio.
6. Capas de detalle: HUD, tutorial de 30 segundos, mochila, ingreso pasivo,
   cristales raros, eventos, sonidos con licencia, DataStore seguro.
7. Publicación privada/de prueba → correcciones → público, con icono propio,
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
