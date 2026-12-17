# Skill propia: probar-en-studio

Nada se da por bueno sin probarlo en Studio. Aquí solo se prueba lo comprobable
sin Studio; el resto lo confirma Santiago en su PC.

## Pasos
1. Aquí: XML/referents, Luau compila, script idéntico en `.rbxlx`/`.lua`/`src/`,
   revisión de lógica (spawn, colisiones, debounce, bucles con `task.wait`).
2. Santiago en Studio: abrir el `.rbxlx`, Play, jugar el bucle completo,
   consola F9 sin errores rojos.
3. Team Test con 2 jugadores y prueba en móvil (táctil y rendimiento).
4. Anotar cada fallo en `docs/errores.md` con el error exacto y el paso donde pasó.

## Errores comunes
- Afirmar "funciona" por compilar: compilar no prueba el juego.
- Probar solo el camino feliz: probar también morir, caer, no tener monedas,
  ser atrapado y salir/entrar.
- Unir a `main` o publicar sin la prueba de Studio.

## Verificación
Lista de `docs/errores.md` marcada punto por punto por Santiago, consola limpia.
