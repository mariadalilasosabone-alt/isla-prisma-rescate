# Skill propia: balancear-economia

Una sola estadística puerta (velocidad) y números que se entienden de un vistazo.

## Pasos
1. Valor por zona según riesgo y distancia: Playa 10, Bosque 30, Volcán 80.
2. Peso al cargar: −2 de velocidad por nivel de zona (14/12/10 cargando).
3. Centinela más lento que el jugador sin carga y con radio limitado a su zona:
   escapar debe ser posible, comprar velocidad debe notarse.
4. Costo de mejora creciente: 50×(nivel+1), máximo nivel 10. Primera mejora en
   ~5 viajes cortos: recompensa rápida al empezar.
5. El servidor valida monedas y costos; el cliente nunca decide.

## Errores comunes
- Centinela más rápido que el jugador cargando: captura segura, frustración.
- Primera mejora demasiado lejos: el jugador se aburre antes de progresar.
- Inflación: si todo da mucho, nada vale; subir costos al ritmo de las ganancias.

## Verificación
Cronometrar un viaje por zona y contar viajes por mejora; ajustar con la prueba
real de Santiago, no solo con cuentas.
