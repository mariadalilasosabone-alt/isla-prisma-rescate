-- Isla Prisma: Rescate de Cristales v0.3 (Cueva, Cielo, ingreso pasivo y evento)
-- Pon este codigo en un Script dentro de ServerScriptService y pulsa Play.
-- Si el mapa ya existe (archivo .rbxlx), no lo duplica: solo activa el juego.
-- Mecanica: recoge cristales (mochila 1->2->3), cargalos (pesan), entregalos
-- en el altar, esquiva centinelas, compra velocidad y mochila. Cristales
-- raros x5 ocasionales. Progreso guardado con DataStore seguro.
-- Todo lo valida el servidor: valores, costos, distancias y tiempos.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local DataStoreService = game:GetService("DataStoreService")

local PARTES = {
	{ carpeta = "Plataformas", nombre = "Base", clase = "Part", tamano = {36, 2, 36}, posicion = {0, 0, 0}, color = {106, 204, 140}, material = "SmoothPlastic", colision = true, forma = nil },
	{ carpeta = "Plataformas", nombre = "Spawn", clase = "SpawnLocation", tamano = {8, 1, 8}, posicion = {0, 1.5, 11}, color = {240, 240, 240}, material = "SmoothPlastic", colision = true, forma = nil },
	{ carpeta = "Altar", nombre = "AltarBase", clase = "Part", tamano = {10, 2, 10}, posicion = {0, 2, -10}, color = {95, 39, 205}, material = "SmoothPlastic", colision = true, forma = nil },
	{ carpeta = "Altar", nombre = "ZonaAltar", clase = "Part", tamano = {10, 1, 10}, posicion = {0, 3.5, -10}, color = {72, 219, 251}, material = "Neon", colision = false, forma = nil },
	{ carpeta = "Altar", nombre = "CristalAltar", clase = "Part", tamano = {4, 4, 4}, posicion = {0, 7, -10}, color = {72, 219, 251}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Tienda", nombre = "PadVelocidad", clase = "Part", tamano = {8, 1, 8}, posicion = {12, 1.5, 9}, color = {255, 159, 67}, material = "Neon", colision = true, forma = nil },
	{ carpeta = "", nombre = "Oceano", clase = "Part", tamano = {430, 2, 130}, posicion = {150, -6, 0}, color = {41, 128, 185}, material = "SmoothPlastic", colision = false, forma = nil },
	{ carpeta = "Plataformas", nombre = "Puente1", clase = "Part", tamano = {30, 2, 10}, posicion = {33, 0, 0}, color = {190, 150, 100}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Plataformas", nombre = "Playa", clase = "Part", tamano = {30, 2, 30}, posicion = {63, 0, 0}, color = {245, 222, 160}, material = "SmoothPlastic", colision = true, forma = nil },
	{ carpeta = "Plataformas", nombre = "Puente2", clase = "Part", tamano = {30, 2, 10}, posicion = {93, 1, 0}, color = {190, 150, 100}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Plataformas", nombre = "Bosque", clase = "Part", tamano = {34, 2, 34}, posicion = {125, 2, 0}, color = {46, 140, 80}, material = "SmoothPlastic", colision = true, forma = nil },
	{ carpeta = "Plataformas", nombre = "Puente3", clase = "Part", tamano = {30, 2, 10}, posicion = {157, 3, 0}, color = {120, 110, 110}, material = "SmoothPlastic", colision = true, forma = nil },
	{ carpeta = "Plataformas", nombre = "Volcan", clase = "Part", tamano = {34, 2, 34}, posicion = {189, 4, 0}, color = {70, 64, 70}, material = "SmoothPlastic", colision = true, forma = nil },
	{ carpeta = "", nombre = "Lava1", clase = "Part", tamano = {10, 1, 10}, posicion = {182, 5.5, -9}, color = {255, 60, 40}, material = "Neon", colision = true, forma = nil },
	{ carpeta = "", nombre = "Lava2", clase = "Part", tamano = {10, 1, 10}, posicion = {196, 5.5, 9}, color = {255, 60, 40}, material = "Neon", colision = true, forma = nil },
	{ carpeta = "Centinelas", nombre = "CentinelaBosque", clase = "Part", tamano = {4, 7, 4}, posicion = {125, 6.5, 0}, color = {200, 40, 60}, material = "Neon", colision = false, forma = nil },
	{ carpeta = "Centinelas", nombre = "CentinelaVolcan", clase = "Part", tamano = {4, 7, 4}, posicion = {189, 8.5, 0}, color = {255, 80, 30}, material = "Neon", colision = false, forma = nil },
	{ carpeta = "Cristales", nombre = "CristalPlaya1", clase = "Part", tamano = {2.6, 2.6, 2.6}, posicion = {55, 3, -8}, color = {72, 219, 251}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Cristales", nombre = "CristalPlaya2", clase = "Part", tamano = {2.6, 2.6, 2.6}, posicion = {63, 3, 0}, color = {72, 219, 251}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Cristales", nombre = "CristalPlaya3", clase = "Part", tamano = {2.6, 2.6, 2.6}, posicion = {71, 3, 8}, color = {72, 219, 251}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Cristales", nombre = "CristalBosque1", clase = "Part", tamano = {2.8, 2.8, 2.8}, posicion = {116, 5, -9}, color = {46, 230, 130}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Cristales", nombre = "CristalBosque2", clase = "Part", tamano = {2.8, 2.8, 2.8}, posicion = {125, 5, 0}, color = {46, 230, 130}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Cristales", nombre = "CristalBosque3", clase = "Part", tamano = {2.8, 2.8, 2.8}, posicion = {134, 5, 9}, color = {46, 230, 130}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Cristales", nombre = "CristalVolcan1", clase = "Part", tamano = {3, 3, 3}, posicion = {180, 7, -9}, color = {255, 170, 0}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Cristales", nombre = "CristalVolcan2", clase = "Part", tamano = {3, 3, 3}, posicion = {189, 7, 0}, color = {255, 170, 0}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Cristales", nombre = "CristalVolcan3", clase = "Part", tamano = {3, 3, 3}, posicion = {198, 7, 9}, color = {255, 170, 0}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "Tronco1", clase = "Part", tamano = {2, 7, 2}, posicion = {114, 6.5, -12}, color = {121, 85, 50}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "Hojas1", clase = "Part", tamano = {7, 7, 7}, posicion = {114, 12, -12}, color = {39, 174, 96}, material = "SmoothPlastic", colision = true, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "Tronco2", clase = "Part", tamano = {2, 7, 2}, posicion = {136, 6.5, 12}, color = {121, 85, 50}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "Hojas2", clase = "Part", tamano = {7, 7, 7}, posicion = {136, 12, 12}, color = {39, 174, 96}, material = "SmoothPlastic", colision = true, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "Roca1", clase = "Part", tamano = {5, 5, 5}, posicion = {178, 7.5, 12}, color = {100, 95, 105}, material = "SmoothPlastic", colision = true, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "Roca2", clase = "Part", tamano = {5, 5, 5}, posicion = {200, 7.5, -12}, color = {100, 95, 105}, material = "SmoothPlastic", colision = true, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco", clase = "Part", tamano = {2, 8, 2}, posicion = {54, 5, 11}, color = {160, 120, 80}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHojas", clase = "Part", tamano = {8, 4, 8}, posicion = {54, 10, 11}, color = {60, 200, 110}, material = "SmoothPlastic", colision = true, forma = "Ball" },
	{ carpeta = "Tienda", nombre = "PadMochila", clase = "Part", tamano = {8, 1, 8}, posicion = {-12, 1.5, 9}, color = {155, 89, 245}, material = "Neon", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaPosteAltar1", clase = "Part", tamano = {1, 5, 1}, posicion = {-7, 3.5, -14}, color = {90, 60, 40}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlamaAltar1", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {-7, 6.6, -14}, color = {255, 170, 60}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "AntorchaPosteAltar2", clase = "Part", tamano = {1, 5, 1}, posicion = {7, 3.5, -14}, color = {90, 60, 40}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlamaAltar2", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {7, 6.6, -14}, color = {255, 170, 60}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "CristalDecorBase1", clase = "Part", tamano = {2.2, 3.4, 2.2}, posicion = {-15, 2.6, -4}, color = {72, 219, 251}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "CristalDecorBase2", clase = "Part", tamano = {2.2, 3.4, 2.2}, posicion = {15, 2.6, -4}, color = {155, 89, 245}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "ArbustoBase1", clase = "Part", tamano = {3.4, 2.6, 3.4}, posicion = {-15, 2.2, 14}, color = {46, 180, 100}, material = "SmoothPlastic", colision = true, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "ArbustoBase2", clase = "Part", tamano = {3.4, 2.6, 3.4}, posicion = {15, 2.2, 14}, color = {46, 180, 100}, material = "SmoothPlastic", colision = true, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco2", clase = "Part", tamano = {2, 8, 2}, posicion = {72, 5, -11}, color = {160, 120, 80}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHojas2", clase = "Part", tamano = {8, 4, 8}, posicion = {72, 10, -11}, color = {60, 200, 110}, material = "SmoothPlastic", colision = true, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco3", clase = "Part", tamano = {2, 8, 2}, posicion = {52, 5, -12}, color = {160, 120, 80}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHojas3", clase = "Part", tamano = {8, 4, 8}, posicion = {52, 10, -12}, color = {60, 200, 110}, material = "SmoothPlastic", colision = true, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "RocaPlaya1", clase = "Part", tamano = {4, 4, 4}, posicion = {74, 2.5, 10}, color = {100, 95, 105}, material = "SmoothPlastic", colision = true, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "ArbustoPlaya1", clase = "Part", tamano = {3.4, 2.6, 3.4}, posicion = {58, 2.2, 12}, color = {90, 200, 120}, material = "SmoothPlastic", colision = true, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "AntorchaPostePlaya1", clase = "Part", tamano = {1, 5, 1}, posicion = {50, 3.5, -4}, color = {90, 60, 40}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlamaPlaya1", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {50, 6.6, -4}, color = {255, 170, 60}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "AntorchaPostePlaya2", clase = "Part", tamano = {1, 5, 1}, posicion = {76, 3.5, 4}, color = {90, 60, 40}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlamaPlaya2", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {76, 6.6, 4}, color = {255, 170, 60}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "Tronco3", clase = "Part", tamano = {2, 6.3, 2}, posicion = {112, 6.15, 12}, color = {121, 85, 50}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "Hojas3", clase = "Part", tamano = {6.3, 6.3, 6.3}, posicion = {112, 11.1, 12}, color = {39, 174, 96}, material = "SmoothPlastic", colision = true, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "Tronco4", clase = "Part", tamano = {2, 7.700000000000001, 2}, posicion = {138, 6.8500000000000005, -12}, color = {121, 85, 50}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "Hojas4", clase = "Part", tamano = {7.700000000000001, 7.700000000000001, 7.700000000000001}, posicion = {138, 12.9, -12}, color = {39, 174, 96}, material = "SmoothPlastic", colision = true, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "Tronco5", clase = "Part", tamano = {2, 5.6000000000000005, 2}, posicion = {125, 5.800000000000001, 14}, color = {121, 85, 50}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "Hojas5", clase = "Part", tamano = {5.6000000000000005, 5.6000000000000005, 5.6000000000000005}, posicion = {125, 10.2, 14}, color = {39, 174, 96}, material = "SmoothPlastic", colision = true, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "CristalDecorBosque1", clase = "Part", tamano = {2.2, 3.4, 2.2}, posicion = {110, 4.6, -6}, color = {46, 230, 130}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "CristalDecorBosque2", clase = "Part", tamano = {2.2, 3.4, 2.2}, posicion = {140, 4.6, 6}, color = {46, 230, 130}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "ArbustoBosque1", clase = "Part", tamano = {3.4, 2.6, 3.4}, posicion = {118, 4.2, -13}, color = {46, 180, 100}, material = "SmoothPlastic", colision = true, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "AntorchaPosteBosque1", clase = "Part", tamano = {1, 5, 1}, posicion = {110, 5.5, 4}, color = {90, 60, 40}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlamaBosque1", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {110, 8.6, 4}, color = {255, 170, 60}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "AntorchaPosteBosque2", clase = "Part", tamano = {1, 5, 1}, posicion = {140, 5.5, -4}, color = {90, 60, 40}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlamaBosque2", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {140, 8.6, -4}, color = {255, 170, 60}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "Roca3", clase = "Part", tamano = {4, 4, 4}, posicion = {176, 7.5, -13}, color = {100, 95, 105}, material = "SmoothPlastic", colision = true, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "Roca4", clase = "Part", tamano = {4, 4, 4}, posicion = {202, 7.5, 13}, color = {100, 95, 105}, material = "SmoothPlastic", colision = true, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "CristalDecorVolcan1", clase = "Part", tamano = {2.2, 3.4, 2.2}, posicion = {174, 6.6, 6}, color = {255, 170, 0}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "CristalDecorVolcan2", clase = "Part", tamano = {2.2, 3.4, 2.2}, posicion = {204, 6.6, -6}, color = {255, 120, 40}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "AntorchaPosteVolcan1", clase = "Part", tamano = {1, 5, 1}, posicion = {174, 7.5, -4}, color = {90, 60, 40}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlamaVolcan1", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {174, 10.6, -4}, color = {255, 170, 60}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "AntorchaPosteVolcan2", clase = "Part", tamano = {1, 5, 1}, posicion = {204, 7.5, 4}, color = {90, 60, 40}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlamaVolcan2", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {204, 10.6, 4}, color = {255, 170, 60}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "AntorchaPostePuente1", clase = "Part", tamano = {1, 5, 1}, posicion = {24, 3.5, -4.2}, color = {90, 60, 40}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlamaPuente1", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {24, 6.6, -4.2}, color = {255, 170, 60}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "AntorchaPostePuente2", clase = "Part", tamano = {1, 5, 1}, posicion = {42, 3.5, -4.2}, color = {90, 60, 40}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlamaPuente2", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {42, 6.6, -4.2}, color = {255, 170, 60}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "AntorchaPostePuente3", clase = "Part", tamano = {1, 5, 1}, posicion = {84, 4.5, -4.2}, color = {90, 60, 40}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlamaPuente3", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {84, 7.6, -4.2}, color = {255, 170, 60}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "AntorchaPostePuente4", clase = "Part", tamano = {1, 5, 1}, posicion = {102, 4.5, -4.2}, color = {90, 60, 40}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlamaPuente4", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {102, 7.6, -4.2}, color = {255, 170, 60}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "AntorchaPostePuente5", clase = "Part", tamano = {1, 5, 1}, posicion = {148, 6.5, -4.2}, color = {90, 60, 40}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlamaPuente5", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {148, 9.6, -4.2}, color = {255, 170, 60}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "AntorchaPostePuente6", clase = "Part", tamano = {1, 5, 1}, posicion = {166, 6.5, -4.2}, color = {90, 60, 40}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlamaPuente6", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {166, 9.6, -4.2}, color = {255, 170, 60}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Plataformas", nombre = "Puente4", clase = "Part", tamano = {30, 2, 10}, posicion = {221, 5, 0}, color = {105, 100, 120}, material = "SmoothPlastic", colision = true, forma = nil },
	{ carpeta = "Plataformas", nombre = "Cueva", clase = "Part", tamano = {34, 2, 34}, posicion = {253, 6, 0}, color = {74, 66, 96}, material = "SmoothPlastic", colision = true, forma = nil },
	{ carpeta = "Plataformas", nombre = "Puente5", clase = "Part", tamano = {30, 2, 10}, posicion = {285, 7, 0}, color = {210, 220, 240}, material = "SmoothPlastic", colision = true, forma = nil },
	{ carpeta = "Plataformas", nombre = "Cielo", clase = "Part", tamano = {34, 2, 34}, posicion = {317, 8, 0}, color = {235, 242, 255}, material = "SmoothPlastic", colision = true, forma = nil },
	{ carpeta = "Cristales", nombre = "CristalCueva1", clase = "Part", tamano = {3.2, 3.2, 3.2}, posicion = {244, 9, -9}, color = {170, 90, 255}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Cristales", nombre = "CristalCueva2", clase = "Part", tamano = {3.2, 3.2, 3.2}, posicion = {253, 9, 0}, color = {170, 90, 255}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Cristales", nombre = "CristalCueva3", clase = "Part", tamano = {3.2, 3.2, 3.2}, posicion = {262, 9, 9}, color = {170, 90, 255}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Cristales", nombre = "CristalCielo1", clase = "Part", tamano = {3.4, 3.4, 3.4}, posicion = {308, 11, -9}, color = {255, 120, 200}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Cristales", nombre = "CristalCielo2", clase = "Part", tamano = {3.4, 3.4, 3.4}, posicion = {317, 11, 0}, color = {255, 120, 200}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Cristales", nombre = "CristalCielo3", clase = "Part", tamano = {3.4, 3.4, 3.4}, posicion = {326, 11, 9}, color = {255, 120, 200}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Centinelas", nombre = "CentinelaCueva", clase = "Part", tamano = {4, 7, 4}, posicion = {253, 10.5, 0}, color = {140, 60, 220}, material = "Neon", colision = false, forma = nil },
	{ carpeta = "Centinelas", nombre = "CentinelaCielo", clase = "Part", tamano = {4, 7, 4}, posicion = {317, 12.5, 0}, color = {255, 60, 170}, material = "Neon", colision = false, forma = nil },
	{ carpeta = "Decoracion", nombre = "RocaCueva1", clase = "Part", tamano = {5, 5, 5}, posicion = {240, 9.5, 12}, color = {80, 74, 96}, material = "SmoothPlastic", colision = true, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "RocaCueva2", clase = "Part", tamano = {5, 5, 5}, posicion = {266, 9.5, -12}, color = {80, 74, 96}, material = "SmoothPlastic", colision = true, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "RocaCueva3", clase = "Part", tamano = {4, 4, 4}, posicion = {266, 9, 12}, color = {92, 86, 110}, material = "SmoothPlastic", colision = true, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "CristalDecorCueva1", clase = "Part", tamano = {2.2, 3.4, 2.2}, posicion = {242, 8.6, -6}, color = {170, 90, 255}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "CristalDecorCueva2", clase = "Part", tamano = {2.2, 3.4, 2.2}, posicion = {264, 8.6, 6}, color = {170, 90, 255}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "AntorchaPosteCueva1", clase = "Part", tamano = {1, 5, 1}, posicion = {240, 9.5, -4}, color = {90, 60, 40}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlamaCueva1", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {240, 12.6, -4}, color = {255, 170, 60}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "AntorchaPosteCueva2", clase = "Part", tamano = {1, 5, 1}, posicion = {266, 9.5, 4}, color = {90, 60, 40}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlamaCueva2", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {266, 12.6, 4}, color = {255, 170, 60}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "Nube1", clase = "Part", tamano = {9, 3.4, 7}, posicion = {304, 10.4, 12}, color = {255, 255, 255}, material = "SmoothPlastic", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "Nube2", clase = "Part", tamano = {9, 3.4, 7}, posicion = {330, 10.4, -12}, color = {255, 255, 255}, material = "SmoothPlastic", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "Nube3", clase = "Part", tamano = {9, 3.4, 7}, posicion = {330, 10.4, 12}, color = {255, 255, 255}, material = "SmoothPlastic", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "CristalDecorCielo1", clase = "Part", tamano = {2.2, 3.4, 2.2}, posicion = {306, 10.6, -6}, color = {255, 120, 200}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "CristalDecorCielo2", clase = "Part", tamano = {2.2, 3.4, 2.2}, posicion = {328, 10.6, 6}, color = {255, 120, 200}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "AntorchaPosteCielo1", clase = "Part", tamano = {1, 5, 1}, posicion = {304, 11.5, -4}, color = {90, 60, 40}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlamaCielo1", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {304, 14.6, -4}, color = {255, 170, 60}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "AntorchaPosteCielo2", clase = "Part", tamano = {1, 5, 1}, posicion = {330, 11.5, 4}, color = {90, 60, 40}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlamaCielo2", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {330, 14.6, 4}, color = {255, 170, 60}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "AntorchaPostePuente7", clase = "Part", tamano = {1, 5, 1}, posicion = {214, 8.5, -4.2}, color = {90, 60, 40}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlamaPuente7", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {214, 11.6, -4.2}, color = {255, 170, 60}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "AntorchaPostePuente8", clase = "Part", tamano = {1, 5, 1}, posicion = {230, 8.5, -4.2}, color = {90, 60, 40}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlamaPuente8", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {230, 11.6, -4.2}, color = {255, 170, 60}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "AntorchaPostePuente9", clase = "Part", tamano = {1, 5, 1}, posicion = {278, 10.5, -4.2}, color = {90, 60, 40}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlamaPuente9", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {278, 13.6, -4.2}, color = {255, 170, 60}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "AntorchaPostePuente10", clase = "Part", tamano = {1, 5, 1}, posicion = {294, 10.5, -4.2}, color = {90, 60, 40}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlamaPuente10", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {294, 13.6, -4.2}, color = {255, 170, 60}, material = "Neon", colision = false, forma = "Ball" },
}

local HUD_FUENTE = [==[
-- Isla Prisma v0.3: HUD del jugador (LocalScript en StarterGui).
-- Solo muestra datos: monedas y entregas de leaderstats, y atributos que
-- pone el servidor (carga, capacidad, costos, objetivo). No decide nada.

local Players = game:GetService("Players")
local jugador = Players.LocalPlayer
local guiJugador = jugador:WaitForChild("PlayerGui")
if guiJugador:FindFirstChild("HudIslaPrisma") then return end

local gui = Instance.new("ScreenGui")
gui.Name = "HudIslaPrisma"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = guiJugador

local function etiqueta(nombre, posicion, tamano, texto, fondo)
	local marco = Instance.new("TextLabel")
	marco.Name = nombre
	marco.Position = posicion
	marco.Size = tamano
	marco.BackgroundColor3 = fondo
	marco.BackgroundTransparency = 0.25
	marco.TextColor3 = Color3.fromRGB(255, 255, 255)
	marco.Font = Enum.Font.GothamBold
	marco.TextScaled = true
	marco.Text = texto
	local esquina = Instance.new("UICorner")
	esquina.CornerRadius = UDim.new(0, 12)
	esquina.Parent = marco
	local limite = Instance.new("UITextSizeConstraint")
	limite.MaxTextSize = 26
	limite.MinTextSize = 13
	limite.Parent = marco
	marco.Parent = gui
	return marco
end

local monedas = etiqueta("Monedas", UDim2.new(0, 12, 0, 12), UDim2.new(0.3, -16, 0, 52),
	"Monedas: 0", Color3.fromRGB(120, 80, 0))
local carga = etiqueta("Carga", UDim2.new(0, 12, 0, 72), UDim2.new(0.3, -16, 0, 52),
	"Cristales: 0/1", Color3.fromRGB(20, 90, 120))
local mejoras = etiqueta("Mejoras", UDim2.new(0.62, 0, 0, 12), UDim2.new(0.36, -12, 0, 76),
	"Velocidad: -", Color3.fromRGB(70, 40, 120))
local ingreso = etiqueta("Ingreso", UDim2.new(0, 12, 0, 132), UDim2.new(0.3, -16, 0, 44),
	"Altar: +0/min", Color3.fromRGB(30, 110, 70))
local evento = etiqueta("Evento", UDim2.new(0.31, 0, 0, 12), UDim2.new(0.29, 0, 0, 52),
	"", Color3.fromRGB(150, 40, 130))
evento.Visible = false
local objetivo = etiqueta("Objetivo", UDim2.new(0.05, 0, 1, -76), UDim2.new(0.9, 0, 0, 58),
	"Objetivo: recoge un cristal", Color3.fromRGB(20, 20, 40))

local stats = jugador:WaitForChild("leaderstats")
local function actualizar()
	monedas.Text = "Monedas: " .. stats.Monedas.Value
	local cantidad = jugador:GetAttribute("CargaCantidad") or 0
	local capacidad = jugador:GetAttribute("Capacidad") or 1
	local valor = jugador:GetAttribute("CargaValor") or 0
	if cantidad > 0 then
		carga.Text = "Cristales: " .. cantidad .. "/" .. capacidad .. " (+" .. valor .. ")"
	else
		carga.Text = "Cristales: 0/" .. capacidad
	end
	local costoVel = jugador:GetAttribute("CostoVelocidad") or 0
	local costoMoc = jugador:GetAttribute("CostoMochila") or 0
	local textoVel = costoVel > 0 and ("Velocidad: " .. costoVel) or "Velocidad: MAX"
	local textoMoc = costoMoc > 0 and ("Mochila: " .. costoMoc) or "Mochila: MAX"
	mejoras.Text = textoVel .. "  |  " .. textoMoc
	ingreso.Text = "Altar: +" .. (jugador:GetAttribute("IngresoPasivo") or 0) .. "/min"
	local textoEvento = jugador:GetAttribute("Evento") or ""
	evento.Text = textoEvento
	evento.Visible = textoEvento ~= ""
	objetivo.Text = jugador:GetAttribute("Objetivo") or "Objetivo: recoge un cristal"
end

stats.Monedas.Changed:Connect(actualizar)
for _, atributo in ipairs({ "CargaCantidad", "CargaValor", "Capacidad",
	"CostoVelocidad", "CostoMochila", "Objetivo", "IngresoPasivo", "Evento" }) do
	jugador:GetAttributeChangedSignal(atributo):Connect(actualizar)
end
actualizar()

]==]

local ZONAS = {
	Playa = { valor = 10, peso = 1 },
	Bosque = { valor = 30, peso = 2 },
	Volcan = { valor = 80, peso = 3 },
	Cueva = { valor = 150, peso = 3 },
	Cielo = { valor = 300, peso = 4 },
}
local CENTINELAS = {
	CentinelaBosque = { zona = "Bosque", velocidad = 11.5, radio = 36 },
	CentinelaVolcan = { zona = "Volcan", velocidad = 12, radio = 36 },
	CentinelaCueva = { zona = "Cueva", velocidad = 12, radio = 36 },
	CentinelaCielo = { zona = "Cielo", velocidad = 12.5, radio = 36 },
}
local VELOCIDAD_BASE = 16
local COSTO_BASE = 50
local NIVEL_MAXIMO = 10
local COSTOS_MOCHILA = { [2] = 250, [3] = 600 }
local CAPACIDAD_MAXIMA = 3
local PROBABILIDAD_RARO = 0.12
local MULTIPLICADOR_RARO = 5
local INGRESO_POR_ENTREGAS = 5 -- 1 moneda/min por cada 5 entregas
local INGRESO_TOPE = 30 -- maximo de monedas por minuto
local EVENTO_ESPERA = 300 -- segundos entre lluvias de cristales
local EVENTO_DURACION = 45 -- segundos de entregas x2
local multiplicadorEvento = 1
local textoEvento = ""

local function carpeta(padre, nombre)
	local f = padre:FindFirstChild(nombre)
	if not f then
		f = Instance.new("Folder")
		f.Name = nombre
		f.Parent = padre
	end
	return f
end

local raiz = Workspace:FindFirstChild("IslaPrisma")
if not raiz then
	raiz = Instance.new("Folder")
	raiz.Name = "IslaPrisma"
	raiz.Parent = Workspace
	for _, datos in ipairs(PARTES) do
		local padre = raiz
		if datos.carpeta ~= "" then
			padre = carpeta(raiz, datos.carpeta)
		end
		local parte = Instance.new(datos.clase)
		parte.Name = datos.nombre
		parte.Size = Vector3.new(datos.tamano[1], datos.tamano[2], datos.tamano[3])
		parte.Position = Vector3.new(datos.posicion[1], datos.posicion[2], datos.posicion[3])
		parte.Color = Color3.fromRGB(datos.color[1], datos.color[2], datos.color[3])
		parte.Material = Enum.Material[datos.material]
		parte.Anchored = true
		parte.CanCollide = datos.colision
		if datos.forma then
			parte.Shape = Enum.PartType[datos.forma]
		end
		if datos.clase == "SpawnLocation" then
			parte.Neutral = true
		end
		parte.Parent = padre
	end
	print("Isla Prisma: mapa creado")
end

Lighting.ClockTime = 15.5
Lighting.Brightness = 2.5
Lighting.Ambient = Color3.fromRGB(90, 95, 120)
Lighting.OutdoorAmbient = Color3.fromRGB(140, 150, 175)
Lighting.FogColor = Color3.fromRGB(170, 200, 230)
Lighting.FogStart = 220
Lighting.FogEnd = 520

local function letrero(parte, texto, alto)
	if not parte then return end
	local gui = parte:FindFirstChild("Letrero")
	if not gui then
		gui = Instance.new("BillboardGui")
		gui.Name = "Letrero"
		gui.Size = UDim2.new(0, 260, 0, 56)
		gui.StudsOffset = Vector3.new(0, alto or 4, 0)
		gui.AlwaysOnTop = true
		local etiqueta = Instance.new("TextLabel")
		etiqueta.Size = UDim2.new(1, 0, 1, 0)
		etiqueta.BackgroundTransparency = 0.35
		etiqueta.BackgroundColor3 = Color3.fromRGB(20, 20, 40)
		etiqueta.TextColor3 = Color3.fromRGB(255, 255, 255)
		etiqueta.TextScaled = true
		etiqueta.Font = Enum.Font.GothamBold
		etiqueta.Parent = gui
		gui.Parent = parte
	end
	gui.TextLabel.Text = texto
end

letrero(raiz:WaitForChild("Altar"):WaitForChild("ZonaAltar"), "1. ENTREGA CRISTALES AQUI")
letrero(raiz:WaitForChild("Tienda"):WaitForChild("PadVelocidad"), "VELOCIDAD +2 (desde 50)")
letrero(raiz:WaitForChild("Tienda"):WaitForChild("PadMochila"), "MOCHILA +1 (desde 250)")
letrero(raiz:WaitForChild("Plataformas"):WaitForChild("Playa"), "PLAYA: cristal = 10")
letrero(raiz:WaitForChild("Plataformas"):WaitForChild("Bosque"), "BOSQUE: 30 - CUIDADO, CENTINELA")
letrero(raiz:WaitForChild("Plataformas"):WaitForChild("Volcan"), "VOLCAN: 80 - PELIGRO, LAVA")
letrero(raiz:WaitForChild("Plataformas"):WaitForChild("Cueva"), "CUEVA: 150 - CENTINELA VIOLETA")
letrero(raiz:WaitForChild("Plataformas"):WaitForChild("Cielo"), "CIELO: 300 - SOLO PARA RAPIDOS")
letrero(raiz:WaitForChild("Plataformas"):WaitForChild("Spawn"),
	"TUTORIAL: cruza el puente, recoge un cristal y traelo al altar", 7)

for _, parte in ipairs(raiz:WaitForChild("Decoracion"):GetChildren()) do
	if parte:IsA("BasePart") and not parte:FindFirstChild("LuzDecor") then
		if string.match(parte.Name, "^AntorchaLlama") then
			local luz = Instance.new("PointLight")
			luz.Name = "LuzDecor"
			luz.Color = Color3.fromRGB(255, 170, 80)
			luz.Brightness = 1.4
			luz.Range = 14
			luz.Parent = parte
		elseif string.match(parte.Name, "^CristalDecor") then
			local luz = Instance.new("PointLight")
			luz.Name = "LuzDecor"
			luz.Color = parte.Color
			luz.Brightness = 0.8
			luz.Range = 10
			luz.Parent = parte
		end
	end
end

local plantillaHud = StarterGui:FindFirstChild("HudCliente")
if not plantillaHud then
	plantillaHud = Instance.new("LocalScript")
	plantillaHud.Name = "HudCliente"
	plantillaHud.Source = HUD_FUENTE
	plantillaHud.Parent = StarterGui
end

local almacen = nil
if game.PlaceId ~= 0 then
	local ok, resultado = pcall(function()
		return DataStoreService:GetDataStore("IslaPrismaV1")
	end)
	if ok then
		almacen = resultado
	else
		warn("Isla Prisma: DataStore no disponible, la sesion sigue sin guardado")
	end
else
	warn("Isla Prisma: lugar sin publicar, guardado desactivado en esta sesion")
end

local function conReintentos(accion, descripcion)
	for intento = 1, 3 do
		local ok, resultado = pcall(accion)
		if ok then
			return true, resultado
		end
		warn("Isla Prisma: " .. descripcion .. " fallo (intento " .. intento .. ")")
		if intento < 3 then
			task.wait(2 ^ intento)
		end
	end
	return false, nil
end

local datosJugador = {}

local function costoVelocidad(datos)
	if datos.nivelVelocidad >= NIVEL_MAXIMO then return 0 end
	return COSTO_BASE * (datos.nivelVelocidad + 1)
end

local function costoMochila(datos)
	if datos.capacidad >= CAPACIDAD_MAXIMA then return 0 end
	return COSTOS_MOCHILA[datos.capacidad + 1] or 0
end

local function pesoTotal(datos)
	local peso = 0
	for _, entrada in ipairs(datos.carga) do
		peso += entrada.peso
	end
	return peso
end

local function valorTotal(datos)
	local valor = 0
	for _, entrada in ipairs(datos.carga) do
		valor += entrada.valor
	end
	return valor
end

local function ingresoPorMinuto(jugador)
	local stats = jugador:FindFirstChild("leaderstats")
	if not stats then return 0 end
	return math.min(INGRESO_TOPE,
		math.floor(stats.Entregas.Value / INGRESO_POR_ENTREGAS))
end

local function actualizarHud(jugador)
	local datos = datosJugador[jugador]
	if not datos then return end
	jugador:SetAttribute("CargaCantidad", #datos.carga)
	jugador:SetAttribute("CargaValor", valorTotal(datos))
	jugador:SetAttribute("Capacidad", datos.capacidad)
	jugador:SetAttribute("CostoVelocidad", costoVelocidad(datos))
	jugador:SetAttribute("CostoMochila", costoMochila(datos))
	jugador:SetAttribute("Objetivo", datos.objetivo)
	jugador:SetAttribute("IngresoPasivo", ingresoPorMinuto(jugador))
	jugador:SetAttribute("Evento", textoEvento)
end

local function aplicarVelocidad(jugador)
	local datos = datosJugador[jugador]
	local personaje = jugador.Character
	local humanoide = personaje and personaje:FindFirstChildOfClass("Humanoid")
	if datos and humanoide then
		humanoide.WalkSpeed = math.max(6,
			VELOCIDAD_BASE + datos.nivelVelocidad * 2 - pesoTotal(datos) * 2)
	end
end

local hogarCristal = {}
local colorCristal = {}
local tamanoCristal = {}
local function devolverCristal(cristal)
	local soldadura = cristal:FindFirstChild("SoldaduraCarga")
	if soldadura then soldadura:Destroy() end
	cristal.Anchored = true
	cristal.CanTouch = false
	cristal.Transparency = 1
	local letreroRaro = cristal:FindFirstChild("Letrero")
	if letreroRaro then letreroRaro.Enabled = false end
	task.delay(6, function()
		if cristal.Parent then
			cristal.CFrame = hogarCristal[cristal]
			local raro = math.random() < PROBABILIDAD_RARO
			cristal:SetAttribute("Raro", raro)
			if raro then
				cristal.Color = Color3.fromRGB(255, 215, 0)
				cristal.Size = Vector3.new(3.6, 3.6, 3.6)
				letrero(cristal, "CRISTAL RARO x5", 3.4)
				cristal.Letrero.Enabled = true
			else
				cristal.Color = colorCristal[cristal]
				cristal.Size = tamanoCristal[cristal]
			end
			cristal.Transparency = 0
			cristal.CanTouch = true
			cristal:SetAttribute("Tomado", false)
		end
	end)
end

local function quitarCarga(jugador)
	local datos = datosJugador[jugador]
	if not datos or #datos.carga == 0 then return end
	for _, entrada in ipairs(datos.carga) do
		devolverCristal(entrada.cristal)
	end
	datos.carga = {}
	aplicarVelocidad(jugador)
	actualizarHud(jugador)
end

local function jugadorDe(hit)
	local personaje = hit and hit.Parent
	if not personaje then return nil end
	if not personaje:FindFirstChildOfClass("Humanoid") then return nil end
	return Players:GetPlayerFromCharacter(personaje)
end

local function guardarJugador(jugador)
	local datos = datosJugador[jugador]
	local stats = jugador:FindFirstChild("leaderstats")
	if not almacen or not datos or not stats or not datos.cargado then return end
	local registro = {
		monedas = stats.Monedas.Value,
		entregas = stats.Entregas.Value,
		nivelVelocidad = datos.nivelVelocidad,
		capacidad = datos.capacidad,
		ingresoTotal = datos.ingresoTotal,
	}
	conReintentos(function()
		almacen:SetAsync("jugador_" .. jugador.UserId, registro)
	end, "guardar a " .. jugador.Name)
end

local function prepararJugador(jugador)
	if datosJugador[jugador] then return end
	local datos = {
		nivelVelocidad = 0, capacidad = 1, carga = {}, ultimoPad = 0,
		ingresoTotal = 0,
		cargado = false,
		objetivo = "Objetivo: cruza el puente y recoge un cristal de la Playa",
	}
	datosJugador[jugador] = datos
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	for _, nombre in ipairs({ "Monedas", "Entregas", "Velocidad" }) do
		local valor = Instance.new("IntValue")
		valor.Name = nombre
		valor.Parent = stats
	end
	stats.Parent = jugador
	if almacen then
		local ok, registro = conReintentos(function()
			return almacen:GetAsync("jugador_" .. jugador.UserId)
		end, "cargar a " .. jugador.Name)
		if ok and type(registro) == "table" then
			stats.Monedas.Value = math.max(0, tonumber(registro.monedas) or 0)
			stats.Entregas.Value = math.max(0, tonumber(registro.entregas) or 0)
			datos.nivelVelocidad = math.clamp(tonumber(registro.nivelVelocidad) or 0, 0, NIVEL_MAXIMO)
			datos.capacidad = math.clamp(tonumber(registro.capacidad) or 1, 1, CAPACIDAD_MAXIMA)
			datos.ingresoTotal = math.max(0, tonumber(registro.ingresoTotal) or 0)
			stats.Velocidad.Value = datos.nivelVelocidad
			if datos.nivelVelocidad > 0 or stats.Entregas.Value > 0 then
				datos.objetivo = "Objetivo: sigue rescatando cristales, prueba la Cueva y el Cielo"
			end
		end
		datos.cargado = ok
	else
		datos.cargado = false
	end
	actualizarHud(jugador)
	task.delay(1, function()
		local guiJugador = jugador:FindFirstChild("PlayerGui")
		if guiJugador and not guiJugador:FindFirstChild("HudCliente")
			and not guiJugador:FindFirstChild("HudIslaPrisma") then
			plantillaHud:Clone().Parent = guiJugador
		end
	end)
	jugador.CharacterAdded:Connect(function(personaje)
		task.wait(0.2)
		aplicarVelocidad(jugador)
		local humanoide = personaje:WaitForChild("Humanoid")
		humanoide.Died:Connect(function()
			quitarCarga(jugador)
		end)
	end)
	if jugador.Character then
		aplicarVelocidad(jugador)
	end
end

Players.PlayerAdded:Connect(prepararJugador)
for _, jugador in ipairs(Players:GetPlayers()) do
	task.spawn(prepararJugador, jugador)
end
Players.PlayerRemoving:Connect(function(jugador)
	guardarJugador(jugador)
	quitarCarga(jugador)
	datosJugador[jugador] = nil
end)
game:BindToClose(function()
	for _, jugador in ipairs(Players:GetPlayers()) do
		guardarJugador(jugador)
	end
end)
task.spawn(function()
	while true do
		task.wait(120)
		for _, jugador in ipairs(Players:GetPlayers()) do
			guardarJugador(jugador)
		end
	end
end)

for _, cristal in ipairs(raiz:WaitForChild("Cristales"):GetChildren()) do
	if cristal:IsA("BasePart") then
		hogarCristal[cristal] = cristal.CFrame
		colorCristal[cristal] = cristal.Color
		tamanoCristal[cristal] = cristal.Size
		cristal:SetAttribute("Tomado", false)
		cristal:SetAttribute("Raro", false)
		local zona = string.match(cristal.Name, "^Cristal(%a+)")
		cristal.Touched:Connect(function(hit)
			if cristal:GetAttribute("Tomado") then return end
			local jugador = jugadorDe(hit)
			if not jugador then return end
			local datos = datosJugador[jugador]
			if not datos or #datos.carga >= datos.capacidad then return end
			local personaje = jugador.Character
			local raizPersonaje = personaje and personaje:FindFirstChild("HumanoidRootPart")
			if not raizPersonaje then return end
			if (raizPersonaje.Position - cristal.Position).Magnitude > 12 then return end
			cristal:SetAttribute("Tomado", true)
			local raro = cristal:GetAttribute("Raro") == true
			local valor = ZONAS[zona].valor * (raro and MULTIPLICADOR_RARO or 1)
			table.insert(datos.carga, {
				cristal = cristal, zona = zona, valor = valor, peso = ZONAS[zona].peso,
			})
			cristal.Anchored = false
			cristal.CanCollide = false
			cristal.CanTouch = false
			cristal.CFrame = raizPersonaje.CFrame * CFrame.new(0, 3.4 + #datos.carga * 1.9, 0)
			local soldadura = Instance.new("WeldConstraint")
			soldadura.Name = "SoldaduraCarga"
			soldadura.Part0 = raizPersonaje
			soldadura.Part1 = cristal
			soldadura.Parent = cristal
			if datos.objetivo:find("recoge un cristal") then
				datos.objetivo = "Objetivo: lleva el cristal al altar de la isla base"
			end
			aplicarVelocidad(jugador)
			actualizarHud(jugador)
			print(jugador.Name .. " carga un cristal de " .. zona .. " por " .. valor)
		end)
	end
end

local ultimoAltar = {}
raiz:WaitForChild("Altar"):WaitForChild("ZonaAltar").Touched:Connect(function(hit)
	local jugador = jugadorDe(hit)
	if not jugador then return end
	local ahora = os.clock()
	if ultimoAltar[jugador] and ahora - ultimoAltar[jugador] < 1 then return end
	ultimoAltar[jugador] = ahora
	local datos = datosJugador[jugador]
	if not datos or #datos.carga == 0 then return end
	local valor = valorTotal(datos) * multiplicadorEvento
	local cantidad = #datos.carga
	quitarCarga(jugador)
	local stats = jugador:FindFirstChild("leaderstats")
	if stats then
		stats.Monedas.Value += valor
		stats.Entregas.Value += cantidad
	end
	if datos.objetivo:find("altar") then
		datos.objetivo = "Objetivo: con 50 monedas pisa el pad naranja de VELOCIDAD"
	end
	actualizarHud(jugador)
	print(jugador.Name .. " entrego " .. cantidad .. " cristal(es) por " .. valor .. " monedas")
end)

local function conectarPad(nombre, comprar)
	raiz:WaitForChild("Tienda"):WaitForChild(nombre).Touched:Connect(function(hit)
		local jugador = jugadorDe(hit)
		if not jugador then return end
		local datos = datosJugador[jugador]
		if not datos then return end
		local ahora = os.clock()
		if ahora - datos.ultimoPad < 1 then return end
		datos.ultimoPad = ahora
		comprar(jugador, datos)
		actualizarHud(jugador)
	end)
end

conectarPad("PadVelocidad", function(jugador, datos)
	local costo = costoVelocidad(datos)
	if costo == 0 then return end
	local stats = jugador:FindFirstChild("leaderstats")
	if not stats or stats.Monedas.Value < costo then
		print(jugador.Name .. " necesita " .. costo .. " monedas para velocidad")
		return
	end
	stats.Monedas.Value -= costo
	datos.nivelVelocidad += 1
	stats.Velocidad.Value = datos.nivelVelocidad
	if datos.objetivo:find("VELOCIDAD") then
		datos.objetivo = "Objetivo: prueba el Bosque (30) y ahorra para la MOCHILA (250)"
	end
	aplicarVelocidad(jugador)
	print(jugador.Name .. " compro velocidad nivel " .. datos.nivelVelocidad)
end)

conectarPad("PadMochila", function(jugador, datos)
	local costo = costoMochila(datos)
	if costo == 0 then return end
	local stats = jugador:FindFirstChild("leaderstats")
	if not stats or stats.Monedas.Value < costo then
		print(jugador.Name .. " necesita " .. costo .. " monedas para la mochila")
		return
	end
	stats.Monedas.Value -= costo
	datos.capacidad += 1
	datos.objetivo = "Objetivo: cruza el Volcan hasta la Cueva (150) y el Cielo (300)"
	print(jugador.Name .. " compro mochila capacidad " .. datos.capacidad)
end)

for _, nombre in ipairs({ "Lava1", "Lava2" }) do
	raiz:WaitForChild(nombre).Touched:Connect(function(hit)
		local humanoide = hit and hit.Parent and hit.Parent:FindFirstChildOfClass("Humanoid")
		if humanoide then
			humanoide.Health = 0
		end
	end)
end

for _, centinela in ipairs(raiz:WaitForChild("Centinelas"):GetChildren()) do
	local config = CENTINELAS[centinela.Name]
	if config and centinela:IsA("BasePart") then
		local hogar = centinela.Position
		if not centinela:FindFirstChild("LuzCentinela") then
			local luz = Instance.new("PointLight")
			luz.Name = "LuzCentinela"
			luz.Color = Color3.fromRGB(255, 60, 60)
			luz.Brightness = 1.5
			luz.Range = 12
			luz.Parent = centinela
		end
		task.spawn(function()
			while centinela.Parent do
				local paso = task.wait(0.15)
				local objetivo = nil
				local mejorDistancia = config.radio
				for jugador, datos in pairs(datosJugador) do
					local llevaDeZona = false
					for _, entrada in ipairs(datos.carga) do
						if entrada.zona == config.zona then
							llevaDeZona = true
							break
						end
					end
					if llevaDeZona and jugador.Character then
						local raizPersonaje = jugador.Character:FindFirstChild("HumanoidRootPart")
						if raizPersonaje then
							local distancia = (raizPersonaje.Position - hogar).Magnitude
							if distancia < mejorDistancia then
								mejorDistancia = distancia
								objetivo = jugador
							end
						end
					end
				end
				local destino = hogar
				if objetivo then
					destino = objetivo.Character.HumanoidRootPart.Position
				end
				local delta = Vector3.new(destino.X - centinela.Position.X, 0,
					destino.Z - centinela.Position.Z)
				if delta.Magnitude > 1 then
					local avance = math.min(delta.Magnitude, config.velocidad * paso)
					centinela.Position += delta.Unit * avance
				end
				if objetivo then
					local raizPersonaje = objetivo.Character.HumanoidRootPart
					if (raizPersonaje.Position - centinela.Position).Magnitude < 5 then
						print("El centinela de " .. config.zona .. " atrapo a " .. objetivo.Name)
						quitarCarga(objetivo)
					end
				end
			end
		end)
	end
end

task.spawn(function()
	while true do
		task.wait(0.5)
		for jugador in pairs(datosJugador) do
			local personaje = jugador.Character
			local raizPersonaje = personaje and personaje:FindFirstChild("HumanoidRootPart")
			if raizPersonaje and raizPersonaje.Position.Y < -20 then
				raizPersonaje.CFrame = CFrame.new(0, 5, 11)
			end
		end
	end
end)

task.spawn(function()
	while true do
		task.wait(60)
		for jugador, datos in pairs(datosJugador) do
			local pago = ingresoPorMinuto(jugador)
			local stats = jugador:FindFirstChild("leaderstats")
			if pago > 0 and stats then
				stats.Monedas.Value += pago
				datos.ingresoTotal += pago
				actualizarHud(jugador)
			end
		end
	end
end)

local function anunciarEvento(texto)
	textoEvento = texto
	for jugador in pairs(datosJugador) do
		jugador:SetAttribute("Evento", texto)
	end
end

task.spawn(function()
	task.wait(90) -- primera lluvia pronto, para poder probarla
	while true do
		multiplicadorEvento = 2
		for restante = EVENTO_DURACION, 1, -1 do
			anunciarEvento("LLUVIA DE CRISTALES: entregas x2 (" .. restante .. "s)")
			task.wait(1)
		end
		multiplicadorEvento = 1
		anunciarEvento("")
		print("Isla Prisma: termino la lluvia de cristales")
		task.wait(EVENTO_ESPERA)
	end
end)

print("Isla Prisma v0.3 listo: recoge cristales y entregalos en el altar")
