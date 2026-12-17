# Skill propia: construir-mapa

Construir el mapa con partes propias generadas por código, visible al abrir el
`.rbxlx` y recreable desde el script servidor si se parte de un lugar vacío.

## Pasos
1. Definir las partes en una sola lista (carpeta, nombre, tamaño, posición, color,
   material, colisión, forma) en `tools/generar_prototipo.py`.
2. Generar desde esa lista el `.rbxlx` y la tabla Luau del script, para que mapa
   visible y respaldo nunca se desincronicen.
3. El script crea el mapa solo si la carpeta raíz no existe; si el `.rbxlx` ya lo
   trae, solo activa la lógica.
4. Comprobar geometría: puentes sin huecos, escalones ≤1 stud, spawn sobre suelo.

## Errores comunes
- Editar el mapa en Studio y no pasarlo a la lista: la próxima generación lo pierde.
- Partes decorativas con colisión que bloquean el paso.
- Zonas sin letrero: el jugador no sabe cuánto vale ni qué peligro hay.

## Verificación
XML bien formado, referents únicos, script del `.rbxlx` idéntico al `.lua`,
y en Studio: abrir, Play, caminar todo el mapa sin caer ni atascarse.
