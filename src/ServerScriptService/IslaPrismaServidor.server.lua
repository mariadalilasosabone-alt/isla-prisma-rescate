-- Isla Prisma: Rescate de Cristales v0.4 (rediseno visual ultra detallado)
-- Jugabilidad v0.3 intacta; cambia el mapa, la iluminacion y el HUD.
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
	{ carpeta = "", nombre = "Oceano", clase = "Part", tamano = {470, 2, 190}, posicion = {160, -5.6, 0}, color = {32, 140, 205}, material = "Glass", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0.32, luz = nil, fx = nil },
	{ carpeta = "", nombre = "OceanoProfundo", clase = "Part", tamano = {470, 2, 190}, posicion = {160, -8.4, 0}, color = {14, 82, 150}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Ola", clase = "Part", tamano = {6.582157045215524, 0.35, 1.1}, posicion = {91.91039679411176, -4.45, -42.12176267123163}, color = {225, 245, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, -9.077167295436887, 0}, transparencia = 0.55, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Ola2", clase = "Part", tamano = {6.226302581438986, 0.35, 1.1}, posicion = {88.9535195801773, -4.45, -46.630574359515265}, color = {225, 245, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, -0.2096066852966043, 0}, transparencia = 0.55, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Ola3", clase = "Part", tamano = {9.535710958816413, 0.35, 1.1}, posicion = {68.80299956330046, -4.45, -66.1034223497555}, color = {225, 245, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, -10.838984142545316, 0}, transparencia = 0.55, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Ola4", clase = "Part", tamano = {12.95328593804783, 0.35, 1.1}, posicion = {140.34060896737785, -4.45, 76.93717519639725}, color = {225, 245, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, -8.65469842270546, 0}, transparencia = 0.55, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Ola5", clase = "Part", tamano = {8.421992994881247, 0.35, 1.1}, posicion = {226.33857467594464, -4.45, -57.226931016984786}, color = {225, 245, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, -13.123206503671948, 0}, transparencia = 0.55, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Ola6", clase = "Part", tamano = {9.146201520550072, 0.35, 1.1}, posicion = {216.0605056255556, -4.45, -63.910039609376675}, color = {225, 245, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, 11.291993256457786, 0}, transparencia = 0.55, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Ola7", clase = "Part", tamano = {8.814775288734243, 0.35, 1.1}, posicion = {158.15025353729428, -4.45, 59.60607152955876}, color = {225, 245, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, -3.4594834498533675, 0}, transparencia = 0.55, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Ola8", clase = "Part", tamano = {11.442931835257308, 0.35, 1.1}, posicion = {-19.24441269807567, -4.45, 53.513147830385904}, color = {225, 245, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, 7.755274698245319, 0}, transparencia = 0.55, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Ola9", clase = "Part", tamano = {12.335040468732457, 0.35, 1.1}, posicion = {277.6675904433672, -4.45, -52.28661390625294}, color = {225, 245, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, -2.6752525859354943, 0}, transparencia = 0.55, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Ola10", clase = "Part", tamano = {8.60788295925709, 0.35, 1.1}, posicion = {63.25043776151092, -4.45, 66.9103002768548}, color = {225, 245, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, -3.808928862648637, 0}, transparencia = 0.55, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Ola11", clase = "Part", tamano = {7.5211228569337925, 0.35, 1.1}, posicion = {-19.46145181532902, -4.45, 41.53379497899688}, color = {225, 245, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, 3.6388358023336416, 0}, transparencia = 0.55, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Ola12", clase = "Part", tamano = {6.67928007965948, 0.35, 1.1}, posicion = {314.1570567240318, -4.45, 37.021982100731094}, color = {225, 245, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, 3.4703091148262395, 0}, transparencia = 0.55, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Ola13", clase = "Part", tamano = {6.100286454889304, 0.35, 1.1}, posicion = {31.740380007899418, -4.45, -73.31094832013406}, color = {225, 245, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, 12.459689298596587, 0}, transparencia = 0.55, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Ola14", clase = "Part", tamano = {10.973654783439475, 0.35, 1.1}, posicion = {120.71198829039571, -4.45, 41.646541213183525}, color = {225, 245, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, -2.9191340726582364, 0}, transparencia = 0.55, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Ola15", clase = "Part", tamano = {9.722259232220319, 0.35, 1.1}, posicion = {29.464825308658234, -4.45, 41.25169325138761}, color = {225, 245, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, -5.536338929252857, 0}, transparencia = 0.55, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Ola16", clase = "Part", tamano = {9.426240980766089, 0.35, 1.1}, posicion = {150.70814194961864, -4.45, 42.38475889968337}, color = {225, 245, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, 1.9345415837094215, 0}, transparencia = 0.55, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Ola17", clase = "Part", tamano = {12.181074624672135, 0.35, 1.1}, posicion = {246.7086458898986, -4.45, -51.70514283855984}, color = {225, 245, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, 12.06065160380875, 0}, transparencia = 0.55, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Ola18", clase = "Part", tamano = {6.710937427202178, 0.35, 1.1}, posicion = {-8.9394577905869, -4.45, 36.48921208726304}, color = {225, 245, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, 3.79703831609449, 0}, transparencia = 0.55, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Ola19", clase = "Part", tamano = {11.900857638721181, 0.35, 1.1}, posicion = {238.5072831863182, -4.45, -30.402811225518285}, color = {225, 245, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, 12.30686613340843, 0}, transparencia = 0.55, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Ola20", clase = "Part", tamano = {9.840092727713627, 0.35, 1.1}, posicion = {221.61938635407182, -4.45, 40.510794966063514}, color = {225, 245, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, 5.194169837673471, 0}, transparencia = 0.55, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Ola21", clase = "Part", tamano = {11.4252412866477, 0.35, 1.1}, posicion = {11.679375933324721, -4.45, 48.223164143150456}, color = {225, 245, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, -11.407862811394772, 0}, transparencia = 0.55, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Ola22", clase = "Part", tamano = {8.843640550729113, 0.35, 1.1}, posicion = {339.3071065623562, -4.45, 44.58360220705262}, color = {225, 245, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, -5.000399582190447, 0}, transparencia = 0.55, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Ola23", clase = "Part", tamano = {8.86484278875582, 0.35, 1.1}, posicion = {-24.844098933761416, -4.45, -57.415893504511274}, color = {225, 245, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, -7.154280320075145, 0}, transparencia = 0.55, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Ola24", clase = "Part", tamano = {6.181900307644194, 0.35, 1.1}, posicion = {192.18246435789678, -4.45, 38.101707514878655}, color = {225, 245, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, -1.0254011539711776, 0}, transparencia = 0.55, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Ola25", clase = "Part", tamano = {7.5519616407271775, 0.35, 1.1}, posicion = {-32.762665611123076, -4.45, 58.762181994727634}, color = {225, 245, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, 4.3442346996696415, 0}, transparencia = 0.55, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Ola26", clase = "Part", tamano = {9.677836499156093, 0.35, 1.1}, posicion = {-19.274223645246742, -4.45, -81.78143393296261}, color = {225, 245, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, -7.808619910241909, 0}, transparencia = 0.55, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "IslaSuperficie", clase = "Part", tamano = {2.4, 38, 38}, posicion = {0, -0.19999999999999996, 0}, color = {92, 196, 110}, material = "Grass", colision = true, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaBorde", clase = "Part", tamano = {2.0, 41.4, 41.4}, posicion = {0, -1.6, 0}, color = {238, 220, 168}, material = "Sand", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono", clase = "Part", tamano = {3.2, 32.15384615384615, 32.15384615384615}, posicion = {-0.27855536553647364, -4.0, 0.1145575232001077}, color = {96, 90, 104}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono2", clase = "Part", tamano = {3.2, 26.307692307692307, 26.307692307692307}, posicion = {-0.20380513140410073, -7.1, -0.07500975879265814}, color = {82, 76, 90}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono3", clase = "Part", tamano = {3.2, 20.46153846153846, 20.46153846153846}, posicion = {-0.3334172349177733, -10.2, 0.3164903881357022}, color = {96, 90, 104}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono4", clase = "Part", tamano = {3.2, 14.615384615384613, 14.615384615384613}, posicion = {0.44916537683346736, -13.3, 0.5488558080951931}, color = {82, 76, 90}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono5", clase = "Part", tamano = {3.2, 8.769230769230768, 8.769230769230768}, posicion = {-0.011697318036197002, -16.4, -0.15775723946428855}, color = {96, 90, 104}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca", clase = "Part", tamano = {3.275739711256577, 3.2472937154481762, 3.275739711256577}, posicion = {17.271206097465697, -0.8594270898183156, 9.266360663111694}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca2", clase = "Part", tamano = {4.003662656312122, 2.9318119307826724, 4.003662656312122}, posicion = {7.696660718784083, -1.1525392082948684, 18.025576655961}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca3", clase = "Part", tamano = {4.055501240220518, 3.291566351302222, 4.055501240220518}, posicion = {-7.5287732827137015, -1.2845658285578185, 18.096341421886812}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca4", clase = "Part", tamano = {4.3970975739843885, 3.2214764526135324, 4.3970975739843885}, posicion = {-16.680777280867733, -1.330336460440516, 10.29133952923947}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca5", clase = "Part", tamano = {3.1661169216402727, 2.7277636972107646, 3.1661169216402727}, posicion = {-14.701356635469338, -0.4902068946118501, -12.962642981920844}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca6", clase = "Part", tamano = {3.071131080355942, 2.301883539767384, 3.071131080355942}, posicion = {-6.765465706010519, -1.2785017445742994, -18.395338370924186}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca7", clase = "Part", tamano = {4.135948461088251, 4.057981138697934, 4.135948461088251}, posicion = {6.643877187318337, -0.9586939954327478, -18.43960129503431}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca8", clase = "Part", tamano = {3.927963539152861, 3.210093409384681, 3.927963539152861}, posicion = {15.147555948517345, -0.7046804179775781, -12.438309723854637}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Espuma", clase = "Part", tamano = {0.5, 45, 45}, posicion = {0, -4.55, 0}, color = {240, 250, 255}, material = "SmoothPlastic", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0.45, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Plaza", clase = "Part", tamano = {0.4, 25, 25}, posicion = {0, 1.2, 2}, color = {176, 170, 164}, material = "Cobblestone", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PlazaAnillo", clase = "Part", tamano = {0.3, 27.5, 27.5}, posicion = {0, 1.12, 2}, color = {150, 144, 140}, material = "Slate", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PiedraCamino", clase = "Part", tamano = {0.35, 3.3576918192066914, 3.3576918192066914}, posicion = {-0.2725031580617512, 1.53, 9.629561507568676}, color = {168, 162, 158}, material = "Cobblestone", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PiedraCamino2", clase = "Part", tamano = {0.35, 2.6255826728711757, 2.6255826728711757}, posicion = {-0.4428280888022318, 1.53, 7.713420351296367}, color = {168, 162, 158}, material = "Cobblestone", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PiedraCamino3", clase = "Part", tamano = {0.35, 3.518804632489192, 3.518804632489192}, posicion = {-0.3727831778297236, 1.53, 5.068384816051794}, color = {168, 162, 158}, material = "Cobblestone", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PiedraCamino4", clase = "Part", tamano = {0.35, 3.45270111674745, 3.45270111674745}, posicion = {-0.004875625562403174, 1.53, 2.149057744231133}, color = {168, 162, 158}, material = "Cobblestone", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PiedraCamino5", clase = "Part", tamano = {0.35, 3.5371317088972667, 3.5371317088972667}, posicion = {0.1189536975503559, 1.53, -0.4917971425834531}, color = {168, 162, 158}, material = "Cobblestone", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PiedraCamino6", clase = "Part", tamano = {0.35, 3.28660460186448, 3.28660460186448}, posicion = {0.4752274918444631, 1.53, -2.695954655301377}, color = {168, 162, 158}, material = "Cobblestone", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PiedraCamino7", clase = "Part", tamano = {0.35, 2.846590290245201, 2.846590290245201}, posicion = {3.3834639779966293, 1.53, 5.711547130475579}, color = {168, 162, 158}, material = "Cobblestone", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PiedraCamino8", clase = "Part", tamano = {0.35, 2.830979317179423, 2.830979317179423}, posicion = {6.695620658935615, 1.53, 4.519814993061609}, color = {168, 162, 158}, material = "Cobblestone", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PiedraCamino9", clase = "Part", tamano = {0.35, 3.5947009497088778, 3.5947009497088778}, posicion = {9.181020970226697, 1.53, 4.374667740300029}, color = {168, 162, 158}, material = "Cobblestone", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PiedraCamino10", clase = "Part", tamano = {0.35, 3.3945802251040633, 3.3945802251040633}, posicion = {12.733570186547745, 1.53, 3.091968627972645}, color = {168, 162, 158}, material = "Cobblestone", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PiedraCamino11", clase = "Part", tamano = {0.35, 3.073778880254217, 3.073778880254217}, posicion = {15.923068852508216, 1.53, 2.86382627906635}, color = {168, 162, 158}, material = "Cobblestone", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Base", clase = "Part", tamano = {36, 2, 36}, posicion = {0, 0, 0}, color = {92, 196, 110}, material = "Grass", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Spawn", clase = "SpawnLocation", tamano = {8, 1, 8}, posicion = {0, 1.5, 11}, color = {245, 245, 250}, material = "Marble", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "SpawnAnillo", clase = "Part", tamano = {0.35, 11, 11}, posicion = {0, 1.35, 11}, color = {72, 219, 251}, material = "Neon", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0.35, luz = nil, fx = nil },
	{ carpeta = "Altar", nombre = "Escalon", clase = "Part", tamano = {15.0, 0.55, 2.2}, posicion = {0, 1.3, -3.4}, color = {228, 224, 216}, material = "Marble", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Altar", nombre = "Escalon2", clase = "Part", tamano = {13.4, 0.55, 2.2}, posicion = {0, 1.85, -5.1}, color = {228, 224, 216}, material = "Marble", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Altar", nombre = "Escalon3", clase = "Part", tamano = {11.8, 0.55, 2.2}, posicion = {0, 2.4000000000000004, -6.8}, color = {228, 224, 216}, material = "Marble", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Altar", nombre = "Escalon4", clase = "Part", tamano = {10.2, 0.55, 2.2}, posicion = {0, 2.95, -8.5}, color = {228, 224, 216}, material = "Marble", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Altar", nombre = "AltarBase", clase = "Part", tamano = {13, 1.6, 12}, posicion = {0, 2.6, -11}, color = {216, 210, 202}, material = "Marble", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Altar", nombre = "ZonaAltar", clase = "Part", tamano = {10, 0.7, 10}, posicion = {0, 3.75, -11}, color = {72, 219, 251}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0.25, luz = nil, fx = nil },
	{ carpeta = "Altar", nombre = "ColumnaBase", clase = "Part", tamano = {2.2, 0.8, 2.2}, posicion = {-6.2, 3.8, -15.8}, color = {200, 194, 186}, material = "Marble", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Altar", nombre = "Columna", clase = "Part", tamano = {1.7, 9.5, 1.7}, posicion = {-6.2, 8.9, -15.8}, color = {232, 228, 220}, material = "Marble", colision = true, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Altar", nombre = "ColumnaCapitel", clase = "Part", tamano = {2.3, 0.8, 2.3}, posicion = {-6.2, 14.0, -15.8}, color = {200, 194, 186}, material = "Marble", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaPoste", clase = "Part", tamano = {0.7, 4.6, 0.7}, posicion = {-7.936000000000001, 3.3, -15.8}, color = {96, 64, 38}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaCopa", clase = "Part", tamano = {1.5, 0.8, 1.5}, posicion = {-7.936000000000001, 5.8, -15.8}, color = {70, 70, 80}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlama", clase = "Part", tamano = {1.5, 2.0, 1.5}, posicion = {-7.936000000000001, 6.8, -15.8}, color = {255, 176, 66}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = { color = {255, 170, 80}, brillo = 1.6, rango = 15 }, fx = "fuego" },
	{ carpeta = "Altar", nombre = "ColumnaBase2", clase = "Part", tamano = {2.2, 0.8, 2.2}, posicion = {-6.2, 3.8, -6.4}, color = {200, 194, 186}, material = "Marble", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Altar", nombre = "Columna2", clase = "Part", tamano = {1.7, 9.5, 1.7}, posicion = {-6.2, 8.9, -6.4}, color = {232, 228, 220}, material = "Marble", colision = true, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Altar", nombre = "ColumnaCapitel2", clase = "Part", tamano = {2.3, 0.8, 2.3}, posicion = {-6.2, 14.0, -6.4}, color = {200, 194, 186}, material = "Marble", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaPoste2", clase = "Part", tamano = {0.7, 4.6, 0.7}, posicion = {-7.936000000000001, 3.3, -6.4}, color = {96, 64, 38}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaCopa2", clase = "Part", tamano = {1.5, 0.8, 1.5}, posicion = {-7.936000000000001, 5.8, -6.4}, color = {70, 70, 80}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlama2", clase = "Part", tamano = {1.5, 2.0, 1.5}, posicion = {-7.936000000000001, 6.8, -6.4}, color = {255, 176, 66}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = { color = {255, 170, 80}, brillo = 1.6, rango = 15 }, fx = "fuego" },
	{ carpeta = "Altar", nombre = "ColumnaBase3", clase = "Part", tamano = {2.2, 0.8, 2.2}, posicion = {6.2, 3.8, -15.8}, color = {200, 194, 186}, material = "Marble", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Altar", nombre = "Columna3", clase = "Part", tamano = {1.7, 9.5, 1.7}, posicion = {6.2, 8.9, -15.8}, color = {232, 228, 220}, material = "Marble", colision = true, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Altar", nombre = "ColumnaCapitel3", clase = "Part", tamano = {2.3, 0.8, 2.3}, posicion = {6.2, 14.0, -15.8}, color = {200, 194, 186}, material = "Marble", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaPoste3", clase = "Part", tamano = {0.7, 4.6, 0.7}, posicion = {7.936000000000001, 3.3, -15.8}, color = {96, 64, 38}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaCopa3", clase = "Part", tamano = {1.5, 0.8, 1.5}, posicion = {7.936000000000001, 5.8, -15.8}, color = {70, 70, 80}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlama3", clase = "Part", tamano = {1.5, 2.0, 1.5}, posicion = {7.936000000000001, 6.8, -15.8}, color = {255, 176, 66}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = { color = {255, 170, 80}, brillo = 1.6, rango = 15 }, fx = "fuego" },
	{ carpeta = "Altar", nombre = "ColumnaBase4", clase = "Part", tamano = {2.2, 0.8, 2.2}, posicion = {6.2, 3.8, -6.4}, color = {200, 194, 186}, material = "Marble", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Altar", nombre = "Columna4", clase = "Part", tamano = {1.7, 9.5, 1.7}, posicion = {6.2, 8.9, -6.4}, color = {232, 228, 220}, material = "Marble", colision = true, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Altar", nombre = "ColumnaCapitel4", clase = "Part", tamano = {2.3, 0.8, 2.3}, posicion = {6.2, 14.0, -6.4}, color = {200, 194, 186}, material = "Marble", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaPoste4", clase = "Part", tamano = {0.7, 4.6, 0.7}, posicion = {7.936000000000001, 3.3, -6.4}, color = {96, 64, 38}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaCopa4", clase = "Part", tamano = {1.5, 0.8, 1.5}, posicion = {7.936000000000001, 5.8, -6.4}, color = {70, 70, 80}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlama4", clase = "Part", tamano = {1.5, 2.0, 1.5}, posicion = {7.936000000000001, 6.8, -6.4}, color = {255, 176, 66}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = { color = {255, 170, 80}, brillo = 1.6, rango = 15 }, fx = "fuego" },
	{ carpeta = "Altar", nombre = "ArcoViga", clase = "Part", tamano = {15.5, 1.3, 2.4}, posicion = {0, 14.9, -15.8}, color = {222, 216, 208}, material = "Marble", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Altar", nombre = "ArcoViga2", clase = "Part", tamano = {15.5, 1.3, 2.4}, posicion = {0, 14.9, -6.4}, color = {222, 216, 208}, material = "Marble", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Altar", nombre = "ArcoLateral", clase = "Part", tamano = {2.4, 1.3, 12}, posicion = {-6.2, 14.9, -11.1}, color = {222, 216, 208}, material = "Marble", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Altar", nombre = "ArcoLateral2", clase = "Part", tamano = {2.4, 1.3, 12}, posicion = {6.2, 14.9, -11.1}, color = {222, 216, 208}, material = "Marble", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Altar", nombre = "TechoTemplo", clase = "WedgePart", tamano = {17.5, 3.4, 8.2}, posicion = {0, 16.9, -14.6}, color = {124, 84, 190}, material = "Slate", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Altar", nombre = "TechoTemplo2", clase = "WedgePart", tamano = {17.5, 3.4, 8.2}, posicion = {0, 16.9, -7.4}, color = {140, 96, 205}, material = "Slate", colision = false, forma = nil, rotacion = {0, 180, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Altar", nombre = "CristalAltar", clase = "WedgePart", tamano = {4.56, 6.84, 4.56}, posicion = {0, 8.6, -11}, color = {72, 219, 251}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = { color = {72, 219, 251}, brillo = 1.1, rango = 11 }, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta", clase = "WedgePart", tamano = {3.23, 4.18, 3.23}, posicion = {0, 3.66, -11}, color = {72, 219, 251}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Altar", nombre = "AltarAnilloLuz", clase = "Part", tamano = {0.35, 8.5, 8.5}, posicion = {0, 4.25, -11}, color = {160, 240, 255}, material = "Neon", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0.4, luz = nil, fx = nil },
	{ carpeta = "Tienda", nombre = "PuestoSuelo", clase = "Part", tamano = {0.4, 12.5, 12.5}, posicion = {12, 1.2, 9}, color = {196, 160, 112}, material = "WoodPlanks", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Tienda", nombre = "PadVelocidad", clase = "Part", tamano = {8, 1, 8}, posicion = {12, 1.5, 9}, color = {255, 159, 67}, material = "Neon", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0.12, luz = nil, fx = nil },
	{ carpeta = "Tienda", nombre = "PuestoPoste", clase = "Part", tamano = {0.6, 7.6, 0.6}, posicion = {7.4, 5.0, 4.4}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Tienda", nombre = "PuestoPoste2", clase = "Part", tamano = {0.6, 7.6, 0.6}, posicion = {7.4, 5.0, 13.6}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Tienda", nombre = "PuestoPoste3", clase = "Part", tamano = {0.6, 7.6, 0.6}, posicion = {16.6, 5.0, 4.4}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Tienda", nombre = "PuestoPoste4", clase = "Part", tamano = {0.6, 7.6, 0.6}, posicion = {16.6, 5.0, 13.6}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Tienda", nombre = "Toldo", clase = "Part", tamano = {2.3, 0.35, 11.6}, posicion = {7.4, 9.15, 9}, color = {255, 159, 67}, material = "Fabric", colision = false, forma = nil, rotacion = {10, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Tienda", nombre = "Toldo2", clase = "Part", tamano = {2.3, 0.35, 11.6}, posicion = {9.7, 9.15, 9}, color = {250, 248, 244}, material = "Fabric", colision = false, forma = nil, rotacion = {10, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Tienda", nombre = "Toldo3", clase = "Part", tamano = {2.3, 0.35, 11.6}, posicion = {12.0, 9.15, 9}, color = {255, 159, 67}, material = "Fabric", colision = false, forma = nil, rotacion = {10, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Tienda", nombre = "Toldo4", clase = "Part", tamano = {2.3, 0.35, 11.6}, posicion = {14.3, 9.15, 9}, color = {250, 248, 244}, material = "Fabric", colision = false, forma = nil, rotacion = {10, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Tienda", nombre = "Toldo5", clase = "Part", tamano = {2.3, 0.35, 11.6}, posicion = {16.6, 9.15, 9}, color = {255, 159, 67}, material = "Fabric", colision = false, forma = nil, rotacion = {10, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Tienda", nombre = "Mostrador", clase = "Part", tamano = {7.6, 1.8, 1.6}, posicion = {12, 2.6, 13.2}, color = {146, 104, 64}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "GemaTienda", clase = "WedgePart", tamano = {1.32, 1.9800000000000002, 1.32}, posicion = {12, 4.6, 13.2}, color = {255, 159, 67}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta2", clase = "WedgePart", tamano = {0.935, 1.2100000000000002, 0.935}, posicion = {12, 3.1699999999999995, 13.2}, color = {255, 159, 67}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaPoste", clase = "Part", tamano = {0.6, 6.4, 0.6}, posicion = {18.4, 4.2, 4.6}, color = {52, 56, 68}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaGlobo", clase = "Part", tamano = {1.7, 1.7, 1.7}, posicion = {18.4, 7.9, 4.6}, color = {255, 226, 160}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.25, luz = { color = {255, 214, 150}, brillo = 1.5, rango = 16 }, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaTecho", clase = "WedgePart", tamano = {2.4, 0.5, 2.4}, posicion = {18.4, 8.9, 4.6}, color = {52, 56, 68}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Tienda", nombre = "PuestoSuelo2", clase = "Part", tamano = {0.4, 12.5, 12.5}, posicion = {-12, 1.2, 9}, color = {196, 160, 112}, material = "WoodPlanks", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Tienda", nombre = "PadMochila", clase = "Part", tamano = {8, 1, 8}, posicion = {-12, 1.5, 9}, color = {155, 89, 245}, material = "Neon", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0.12, luz = nil, fx = nil },
	{ carpeta = "Tienda", nombre = "PuestoPoste5", clase = "Part", tamano = {0.6, 7.6, 0.6}, posicion = {-16.6, 5.0, 4.4}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Tienda", nombre = "PuestoPoste6", clase = "Part", tamano = {0.6, 7.6, 0.6}, posicion = {-16.6, 5.0, 13.6}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Tienda", nombre = "PuestoPoste7", clase = "Part", tamano = {0.6, 7.6, 0.6}, posicion = {-7.4, 5.0, 4.4}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Tienda", nombre = "PuestoPoste8", clase = "Part", tamano = {0.6, 7.6, 0.6}, posicion = {-7.4, 5.0, 13.6}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Tienda", nombre = "Toldo6", clase = "Part", tamano = {2.3, 0.35, 11.6}, posicion = {-16.6, 9.15, 9}, color = {155, 89, 245}, material = "Fabric", colision = false, forma = nil, rotacion = {10, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Tienda", nombre = "Toldo7", clase = "Part", tamano = {2.3, 0.35, 11.6}, posicion = {-14.3, 9.15, 9}, color = {250, 248, 244}, material = "Fabric", colision = false, forma = nil, rotacion = {10, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Tienda", nombre = "Toldo8", clase = "Part", tamano = {2.3, 0.35, 11.6}, posicion = {-12.000000000000002, 9.15, 9}, color = {155, 89, 245}, material = "Fabric", colision = false, forma = nil, rotacion = {10, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Tienda", nombre = "Toldo9", clase = "Part", tamano = {2.3, 0.35, 11.6}, posicion = {-9.700000000000003, 9.15, 9}, color = {250, 248, 244}, material = "Fabric", colision = false, forma = nil, rotacion = {10, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Tienda", nombre = "Toldo10", clase = "Part", tamano = {2.3, 0.35, 11.6}, posicion = {-7.400000000000002, 9.15, 9}, color = {155, 89, 245}, material = "Fabric", colision = false, forma = nil, rotacion = {10, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Tienda", nombre = "Mostrador2", clase = "Part", tamano = {7.6, 1.8, 1.6}, posicion = {-12, 2.6, 13.2}, color = {146, 104, 64}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "GemaTienda2", clase = "WedgePart", tamano = {1.32, 1.9800000000000002, 1.32}, posicion = {-12, 4.6, 13.2}, color = {155, 89, 245}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta3", clase = "WedgePart", tamano = {0.935, 1.2100000000000002, 0.935}, posicion = {-12, 3.1699999999999995, 13.2}, color = {155, 89, 245}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaPoste2", clase = "Part", tamano = {0.6, 6.4, 0.6}, posicion = {-18.4, 4.2, 4.6}, color = {52, 56, 68}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaGlobo2", clase = "Part", tamano = {1.7, 1.7, 1.7}, posicion = {-18.4, 7.9, 4.6}, color = {255, 226, 160}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.25, luz = { color = {255, 214, 150}, brillo = 1.5, rango = 16 }, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaTecho2", clase = "WedgePart", tamano = {2.4, 0.5, 2.4}, posicion = {-18.4, 8.9, 4.6}, color = {52, 56, 68}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tronco", clase = "Part", tamano = {1.71, 6.175, 1.71}, posicion = {-15, 4.04, -13}, color = {110, 76, 46}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Rama", clase = "Part", tamano = {0.8, 3.23, 0.8}, posicion = {-13.955, 6.89, -13}, color = {110, 76, 46}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, -38}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa", clase = "Part", tamano = {7.03, 6.08, 7.03}, posicion = {-15, 9.739999999999998, -13}, color = {34, 160, 84}, material = "LeafyGrass", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa2", clase = "Part", tamano = {4.56, 3.9899999999999998, 4.56}, posicion = {-12.530000000000001, 8.219999999999999, -11.67}, color = {52, 188, 104}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa3", clase = "Part", tamano = {3.9899999999999998, 3.61, 3.9899999999999998}, posicion = {-17.28, 8.6, -14.52}, color = {28, 146, 76}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tronco2", clase = "Part", tamano = {1.4400000000000002, 5.2, 1.4400000000000002}, posicion = {15.5, 3.5600000000000005, -14}, color = {110, 76, 46}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Rama2", clase = "Part", tamano = {0.8, 2.72, 0.8}, posicion = {16.38, 5.960000000000001, -14}, color = {110, 76, 46}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, -38}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa4", clase = "Part", tamano = {5.920000000000001, 5.120000000000001, 5.920000000000001}, posicion = {15.5, 8.36, -14}, color = {52, 188, 104}, material = "LeafyGrass", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa5", clase = "Part", tamano = {3.84, 3.3600000000000003, 3.84}, posicion = {17.58, 7.08, -12.88}, color = {28, 146, 76}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa6", clase = "Part", tamano = {3.3600000000000003, 3.04, 3.3600000000000003}, posicion = {13.58, 7.4, -15.280000000000001}, color = {39, 174, 96}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Arbusto", clase = "Part", tamano = {3.6, 2.7, 3.6}, posicion = {-15, 2.25, 14}, color = {46, 180, 100}, material = "LeafyGrass", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Arbusto2", clase = "Part", tamano = {2.4, 1.9, 2.4}, posicion = {-13.5, 1.95, 14.8}, color = {46, 180, 100}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Arbusto3", clase = "Part", tamano = {3.6, 2.7, 3.6}, posicion = {15, 2.25, 15}, color = {46, 180, 100}, material = "LeafyGrass", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Arbusto4", clase = "Part", tamano = {2.4, 1.9, 2.4}, posicion = {16.5, 1.95, 15.8}, color = {46, 180, 100}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {-16.312321423387722, 1.65, 2.06817665265058}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {-16.312321423387722, 2.45, 2.06817665265058}, color = {255, 210, 80}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo2", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {11.680083025879009, 1.65, -10.118888256111964}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor2", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {11.680083025879009, 2.45, -10.118888256111964}, color = {170, 130, 255}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo3", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {-10.454049732113935, 1.65, 12.207486018762651}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor3", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {-10.454049732113935, 2.45, 12.207486018762651}, color = {255, 210, 80}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo4", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {3.35497466463063, 1.65, -12.489938344161992}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor4", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {3.35497466463063, 2.45, -12.489938344161992}, color = {255, 255, 255}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo5", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {9.254638573266659, 1.65, -9.545641538046366}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor5", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {9.254638573266659, 2.45, -9.545641538046366}, color = {255, 210, 80}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo6", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {-10.712228211283309, 1.65, -7.784850074592804}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor6", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {-10.712228211283309, 2.45, -7.784850074592804}, color = {255, 110, 170}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo7", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {-10.597960339445033, 1.65, 9.564275265441474}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor7", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {-10.597960339445033, 2.45, 9.564275265441474}, color = {255, 255, 255}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo8", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {11.228282234254188, 1.65, -10.095319289142001}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor8", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {11.228282234254188, 2.45, -10.095319289142001}, color = {170, 130, 255}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo9", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {-10.853532380001823, 1.65, 9.305876267150529}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor9", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {-10.853532380001823, 2.45, 9.305876267150529}, color = {255, 255, 255}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo10", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {10.432436261305034, 1.65, -9.752932702533863}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor10", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {10.432436261305034, 2.45, -9.752932702533863}, color = {255, 110, 170}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo11", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {-5.548233045852641, 1.65, -11.287151616826925}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor11", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {-5.548233045852641, 2.45, -11.287151616826925}, color = {255, 110, 170}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo12", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {15.395262352050574, 1.65, 2.7508999576276927}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor12", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {15.395262352050574, 2.45, 2.7508999576276927}, color = {255, 110, 170}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo13", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {-7.957675970410389, 1.65, -12.21168620640549}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor13", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {-7.957675970410389, 2.45, -12.21168620640549}, color = {170, 130, 255}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo14", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {9.126597390159509, 1.65, 11.15763788734888}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor14", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {9.126597390159509, 2.45, 11.15763788734888}, color = {170, 130, 255}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon1", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {17.0, 0.72, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon12", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {19.5, 0.72, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon13", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {22.0, 0.72, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon14", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {24.5, 0.72, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon15", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {27.0, 0.72, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon16", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {29.5, 0.72, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon17", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {32.0, 0.72, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon18", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {34.5, 0.72, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon19", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {37.0, 0.72, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon110", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {39.5, 0.72, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon111", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {42.0, 0.72, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon112", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {44.5, 0.72, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon113", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {47.0, 0.72, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "VigaPuente", clase = "Part", tamano = {30, 0.8, 0.8}, posicion = {32.0, 0.050000000000000044, -4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0.0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda", clase = "Part", tamano = {30.0, 0.22, 0.22}, posicion = {32.0, 3.5, -4.45}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {0, 0, 0.0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda2", clase = "Part", tamano = {30.0, 0.22, 0.22}, posicion = {32.0, 2.45, -4.45}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {0, 0, 0.0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {17.0, 2.45, -4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente2", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {24.5, 2.45, -4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente3", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {32.0, 2.45, -4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente4", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {39.5, 2.45, -4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente5", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {47.0, 2.45, -4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "VigaPuente2", clase = "Part", tamano = {30, 0.8, 0.8}, posicion = {32.0, 0.050000000000000044, 4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0.0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda3", clase = "Part", tamano = {30.0, 0.22, 0.22}, posicion = {32.0, 3.5, 4.45}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {0, 0, 0.0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda4", clase = "Part", tamano = {30.0, 0.22, 0.22}, posicion = {32.0, 2.45, 4.45}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {0, 0, 0.0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente6", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {17.0, 2.45, 4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente7", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {24.5, 2.45, 4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente8", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {32.0, 2.45, 4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente9", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {39.5, 2.45, 4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente10", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {47.0, 2.45, 4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaPoste3", clase = "Part", tamano = {0.6, 6.4, 0.6}, posicion = {19.5, 4.2, -4.45}, color = {52, 56, 68}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaGlobo3", clase = "Part", tamano = {1.7, 1.7, 1.7}, posicion = {19.5, 7.9, -4.45}, color = {255, 226, 160}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.25, luz = { color = {255, 214, 150}, brillo = 1.5, rango = 16 }, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaTecho3", clase = "WedgePart", tamano = {2.4, 0.5, 2.4}, posicion = {19.5, 8.9, -4.45}, color = {52, 56, 68}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaPoste4", clase = "Part", tamano = {0.6, 6.4, 0.6}, posicion = {44.5, 4.2, 4.45}, color = {52, 56, 68}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaGlobo4", clase = "Part", tamano = {1.7, 1.7, 1.7}, posicion = {44.5, 7.9, 4.45}, color = {255, 226, 160}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.25, luz = { color = {255, 214, 150}, brillo = 1.5, rango = 16 }, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaTecho4", clase = "WedgePart", tamano = {2.4, 0.5, 2.4}, posicion = {44.5, 8.9, 4.45}, color = {52, 56, 68}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon2", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {79.0, 0.72, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon22", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {81.54545454545455, 0.9018181818181819, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon23", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {84.0909090909091, 1.0836363636363637, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon24", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {86.63636363636364, 1.2654545454545454, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon25", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {89.18181818181819, 1.4472727272727273, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon26", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {91.72727272727272, 1.6290909090909091, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon27", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {94.27272727272727, 1.8109090909090908, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon28", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {96.81818181818181, 1.9927272727272725, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon29", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {99.36363636363636, 2.174545454545455, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon210", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {101.9090909090909, 2.3563636363636364, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon211", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {104.45454545454545, 2.538181818181818, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon212", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {107.0, 2.7199999999999998, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "VigaPuente3", clase = "Part", tamano = {28, 0.8, 0.8}, posicion = {93.0, 1.05, -4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 4.085616779974877}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda5", clase = "Part", tamano = {28.071337695236398, 0.22, 0.22}, posicion = {93.0, 4.5, -4.45}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {0, 0, 4.085616779974877}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda6", clase = "Part", tamano = {28.071337695236398, 0.22, 0.22}, posicion = {93.0, 3.45, -4.45}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {0, 0, 4.085616779974877}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente11", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {79.0, 2.45, -4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente12", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {86.63636363636364, 2.995454545454545, -4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente13", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {94.27272727272727, 3.540909090909091, -4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente14", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {101.9090909090909, 4.086363636363637, -4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "VigaPuente4", clase = "Part", tamano = {28, 0.8, 0.8}, posicion = {93.0, 1.05, 4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 4.085616779974877}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda7", clase = "Part", tamano = {28.071337695236398, 0.22, 0.22}, posicion = {93.0, 4.5, 4.45}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {0, 0, 4.085616779974877}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda8", clase = "Part", tamano = {28.071337695236398, 0.22, 0.22}, posicion = {93.0, 3.45, 4.45}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {0, 0, 4.085616779974877}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente15", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {79.0, 2.45, 4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente16", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {86.63636363636364, 2.995454545454545, 4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente17", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {94.27272727272727, 3.540909090909091, 4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente18", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {101.9090909090909, 4.086363636363637, 4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaPoste5", clase = "Part", tamano = {0.6, 6.4, 0.6}, posicion = {81.5, 4.2, -4.45}, color = {52, 56, 68}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaGlobo5", clase = "Part", tamano = {1.7, 1.7, 1.7}, posicion = {81.5, 7.9, -4.45}, color = {255, 226, 160}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.25, luz = { color = {255, 214, 150}, brillo = 1.5, rango = 16 }, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaTecho5", clase = "WedgePart", tamano = {2.4, 0.5, 2.4}, posicion = {81.5, 8.9, -4.45}, color = {52, 56, 68}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaPoste6", clase = "Part", tamano = {0.6, 6.4, 0.6}, posicion = {104.5, 6.2, 4.45}, color = {52, 56, 68}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaGlobo6", clase = "Part", tamano = {1.7, 1.7, 1.7}, posicion = {104.5, 9.9, 4.45}, color = {255, 226, 160}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.25, luz = { color = {255, 214, 150}, brillo = 1.5, rango = 16 }, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaTecho6", clase = "WedgePart", tamano = {2.4, 0.5, 2.4}, posicion = {104.5, 10.9, 4.45}, color = {52, 56, 68}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon3", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {143.0, 2.7199999999999998, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon32", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {145.54545454545453, 2.9018181818181814, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon33", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {148.0909090909091, 3.083636363636364, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon34", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {150.63636363636363, 3.2654545454545456, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon35", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {153.1818181818182, 3.4472727272727273, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon36", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {155.72727272727272, 3.629090909090909, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon37", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {158.27272727272728, 3.8109090909090906, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon38", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {160.8181818181818, 3.9927272727272722, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon39", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {163.36363636363637, 4.174545454545455, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon310", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {165.9090909090909, 4.356363636363636, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon311", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {168.45454545454544, 4.538181818181818, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon312", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {171.0, 4.72, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "VigaPuente5", clase = "Part", tamano = {28, 0.8, 0.8}, posicion = {157.0, 3.05, -4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 4.085616779974877}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda9", clase = "Part", tamano = {28.071337695236398, 0.22, 0.22}, posicion = {157.0, 6.5, -4.45}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {0, 0, 4.085616779974877}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda10", clase = "Part", tamano = {28.071337695236398, 0.22, 0.22}, posicion = {157.0, 5.45, -4.45}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {0, 0, 4.085616779974877}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente19", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {143.0, 4.45, -4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente20", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {150.63636363636363, 4.995454545454545, -4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente21", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {158.27272727272728, 5.540909090909091, -4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente22", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {165.9090909090909, 6.086363636363637, -4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "VigaPuente6", clase = "Part", tamano = {28, 0.8, 0.8}, posicion = {157.0, 3.05, 4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 4.085616779974877}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda11", clase = "Part", tamano = {28.071337695236398, 0.22, 0.22}, posicion = {157.0, 6.5, 4.45}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {0, 0, 4.085616779974877}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda12", clase = "Part", tamano = {28.071337695236398, 0.22, 0.22}, posicion = {157.0, 5.45, 4.45}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {0, 0, 4.085616779974877}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente23", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {143.0, 4.45, 4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente24", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {150.63636363636363, 4.995454545454545, 4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente25", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {158.27272727272728, 5.540909090909091, 4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente26", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {165.9090909090909, 6.086363636363637, 4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaPoste7", clase = "Part", tamano = {0.6, 6.4, 0.6}, posicion = {145.5, 6.2, -4.45}, color = {52, 56, 68}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaGlobo7", clase = "Part", tamano = {1.7, 1.7, 1.7}, posicion = {145.5, 9.9, -4.45}, color = {255, 226, 160}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.25, luz = { color = {255, 214, 150}, brillo = 1.5, rango = 16 }, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaTecho7", clase = "WedgePart", tamano = {2.4, 0.5, 2.4}, posicion = {145.5, 10.9, -4.45}, color = {52, 56, 68}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaPoste8", clase = "Part", tamano = {0.6, 6.4, 0.6}, posicion = {168.5, 8.2, 4.45}, color = {52, 56, 68}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaGlobo8", clase = "Part", tamano = {1.7, 1.7, 1.7}, posicion = {168.5, 11.9, 4.45}, color = {255, 226, 160}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.25, luz = { color = {255, 214, 150}, brillo = 1.5, rango = 16 }, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaTecho8", clase = "WedgePart", tamano = {2.4, 0.5, 2.4}, posicion = {168.5, 12.9, 4.45}, color = {52, 56, 68}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon4", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {207.0, 4.72, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon42", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {209.54545454545453, 4.901818181818181, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon43", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {212.0909090909091, 5.083636363636363, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon44", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {214.63636363636363, 5.265454545454545, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon45", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {217.1818181818182, 5.447272727272727, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon46", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {219.72727272727272, 5.629090909090909, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon47", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {222.27272727272728, 5.810909090909091, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon48", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {224.8181818181818, 5.992727272727272, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon49", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {227.36363636363637, 6.174545454545455, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon410", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {229.9090909090909, 6.356363636363636, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon411", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {232.45454545454544, 6.538181818181818, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon412", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {235.0, 6.72, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "VigaPuente7", clase = "Part", tamano = {28, 0.8, 0.8}, posicion = {221.0, 5.05, -4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 4.085616779974877}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda13", clase = "Part", tamano = {28.071337695236398, 0.22, 0.22}, posicion = {221.0, 8.5, -4.45}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {0, 0, 4.085616779974877}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda14", clase = "Part", tamano = {28.071337695236398, 0.22, 0.22}, posicion = {221.0, 7.45, -4.45}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {0, 0, 4.085616779974877}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente27", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {207.0, 6.45, -4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente28", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {214.63636363636363, 6.995454545454545, -4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente29", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {222.27272727272728, 7.540909090909091, -4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente30", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {229.9090909090909, 8.086363636363636, -4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "VigaPuente8", clase = "Part", tamano = {28, 0.8, 0.8}, posicion = {221.0, 5.05, 4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 4.085616779974877}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda15", clase = "Part", tamano = {28.071337695236398, 0.22, 0.22}, posicion = {221.0, 8.5, 4.45}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {0, 0, 4.085616779974877}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda16", clase = "Part", tamano = {28.071337695236398, 0.22, 0.22}, posicion = {221.0, 7.45, 4.45}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {0, 0, 4.085616779974877}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente31", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {207.0, 6.45, 4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente32", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {214.63636363636363, 6.995454545454545, 4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente33", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {222.27272727272728, 7.540909090909091, 4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente34", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {229.9090909090909, 8.086363636363636, 4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaPoste9", clase = "Part", tamano = {0.6, 6.4, 0.6}, posicion = {209.5, 8.2, -4.45}, color = {52, 56, 68}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaGlobo9", clase = "Part", tamano = {1.7, 1.7, 1.7}, posicion = {209.5, 11.9, -4.45}, color = {255, 226, 160}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.25, luz = { color = {255, 214, 150}, brillo = 1.5, rango = 16 }, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaTecho9", clase = "WedgePart", tamano = {2.4, 0.5, 2.4}, posicion = {209.5, 12.9, -4.45}, color = {52, 56, 68}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaPoste10", clase = "Part", tamano = {0.6, 6.4, 0.6}, posicion = {232.5, 10.2, 4.45}, color = {52, 56, 68}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaGlobo10", clase = "Part", tamano = {1.7, 1.7, 1.7}, posicion = {232.5, 13.9, 4.45}, color = {255, 226, 160}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.25, luz = { color = {255, 214, 150}, brillo = 1.5, rango = 16 }, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaTecho10", clase = "WedgePart", tamano = {2.4, 0.5, 2.4}, posicion = {232.5, 14.9, 4.45}, color = {52, 56, 68}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon5", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {271.0, 6.72, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon52", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {273.54545454545456, 6.901818181818181, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon53", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {276.09090909090907, 7.083636363636363, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon54", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {278.6363636363636, 7.265454545454545, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon55", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {281.1818181818182, 7.447272727272727, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon56", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {283.72727272727275, 7.629090909090909, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon57", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {286.27272727272725, 7.81090909090909, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon58", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {288.8181818181818, 7.992727272727273, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon59", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {291.3636363636364, 8.174545454545456, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon510", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {293.90909090909093, 8.356363636363637, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon511", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {296.45454545454544, 8.538181818181819, 0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Tablon512", clase = "Part", tamano = {2.15, 0.55, 9.4}, posicion = {299.0, 8.72, 0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "VigaPuente9", clase = "Part", tamano = {28, 0.8, 0.8}, posicion = {285.0, 7.05, -4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 4.085616779974877}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda17", clase = "Part", tamano = {28.071337695236398, 0.22, 0.22}, posicion = {285.0, 10.5, -4.45}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {0, 0, 4.085616779974877}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda18", clase = "Part", tamano = {28.071337695236398, 0.22, 0.22}, posicion = {285.0, 9.45, -4.45}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {0, 0, 4.085616779974877}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente35", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {271.0, 8.45, -4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente36", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {278.6363636363636, 8.995454545454544, -4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente37", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {286.27272727272725, 9.54090909090909, -4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente38", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {293.90909090909093, 10.086363636363636, -4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "VigaPuente10", clase = "Part", tamano = {28, 0.8, 0.8}, posicion = {285.0, 7.05, 4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 4.085616779974877}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda19", clase = "Part", tamano = {28.071337695236398, 0.22, 0.22}, posicion = {285.0, 10.5, 4.45}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {0, 0, 4.085616779974877}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda20", clase = "Part", tamano = {28.071337695236398, 0.22, 0.22}, posicion = {285.0, 9.45, 4.45}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {0, 0, 4.085616779974877}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente39", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {271.0, 8.45, 4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente40", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {278.6363636363636, 8.995454545454544, 4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente41", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {286.27272727272725, 9.54090909090909, 4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente42", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {293.90909090909093, 10.086363636363636, 4.45}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaPoste11", clase = "Part", tamano = {0.6, 6.4, 0.6}, posicion = {273.5, 10.2, -4.45}, color = {52, 56, 68}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaGlobo11", clase = "Part", tamano = {1.7, 1.7, 1.7}, posicion = {273.5, 13.9, -4.45}, color = {255, 226, 160}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.25, luz = { color = {255, 214, 150}, brillo = 1.5, rango = 16 }, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaTecho11", clase = "WedgePart", tamano = {2.4, 0.5, 2.4}, posicion = {273.5, 14.9, -4.45}, color = {52, 56, 68}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaPoste12", clase = "Part", tamano = {0.6, 6.4, 0.6}, posicion = {296.5, 12.2, 4.45}, color = {52, 56, 68}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaGlobo12", clase = "Part", tamano = {1.7, 1.7, 1.7}, posicion = {296.5, 15.9, 4.45}, color = {255, 226, 160}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.25, luz = { color = {255, 214, 150}, brillo = 1.5, rango = 16 }, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaTecho12", clase = "WedgePart", tamano = {2.4, 0.5, 2.4}, posicion = {296.5, 16.9, 4.45}, color = {52, 56, 68}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Puente1", clase = "Part", tamano = {31, 1.6, 9.6}, posicion = {32, -0.1499999999999999, 0}, color = {140, 102, 66}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Puente2", clase = "Part", tamano = {31, 1.6, 9.6}, posicion = {93, 0.8500000000000001, 0}, color = {140, 102, 66}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Puente3", clase = "Part", tamano = {31, 1.6, 9.6}, posicion = {157, 2.85, 0}, color = {140, 102, 66}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Puente4", clase = "Part", tamano = {31, 1.6, 9.6}, posicion = {221, 4.85, 0}, color = {140, 102, 66}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Puente5", clase = "Part", tamano = {31, 1.6, 9.6}, posicion = {285, 6.85, 0}, color = {140, 102, 66}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "IslaSuperficie2", clase = "Part", tamano = {2.4, 34, 34}, posicion = {63, -0.19999999999999996, 0}, color = {246, 226, 172}, material = "Sand", colision = true, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaBorde2", clase = "Part", tamano = {2.0, 37.4, 37.4}, posicion = {63, -1.6, 0}, color = {238, 214, 154}, material = "Sand", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono6", clase = "Part", tamano = {3.2, 28.76923076923077, 28.76923076923077}, posicion = {62.23218924791913, -4.0, -0.12968183116361476}, color = {96, 90, 104}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono7", clase = "Part", tamano = {3.2, 23.538461538461537, 23.538461538461537}, posicion = {63.716100675911, -7.1, 0.0069170892511423165}, color = {82, 76, 90}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono8", clase = "Part", tamano = {3.2, 18.307692307692307, 18.307692307692307}, posicion = {62.17986752353862, -10.2, 0.6130535504716119}, color = {96, 90, 104}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono9", clase = "Part", tamano = {3.2, 13.076923076923077, 13.076923076923077}, posicion = {62.78509459850754, -13.3, 0.31465614162625855}, color = {82, 76, 90}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono10", clase = "Part", tamano = {3.2, 7.846153846153845, 7.846153846153845}, posicion = {63.05985166653961, -16.4, -0.2786101031052006}, color = {96, 90, 104}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca9", clase = "Part", tamano = {3.05803455657509, 2.9568630071920845, 3.05803455657509}, posicion = {77.2063733054295, -1.0457248730217241, 10.38936752198036}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca10", clase = "Part", tamano = {4.567398725353078, 3.7426063183988107, 4.567398725353078}, posicion = {66.79019406202498, -0.8325198737265, 17.187042473101375}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca11", clase = "Part", tamano = {4.0153458188574565, 3.448022687879233, 4.0153458188574565}, posicion = {57.216098535759336, -0.5110353586817253, 16.622469246533583}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca12", clase = "Part", tamano = {4.423897839247896, 4.264431716717906, 4.423897839247896}, posicion = {47.695340133423755, -0.7003584091639374, 8.690649364023978}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca13", clase = "Part", tamano = {3.9502116351104313, 3.493839913846532, 3.9502116351104313}, posicion = {50.036921805801384, -0.4041775822254208, -11.904562307413592}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca14", clase = "Part", tamano = {4.489229282427184, 4.416281593742137, 4.489229282427184}, posicion = {56.11357533375006, -0.9797392616208191, -16.196825470321784}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca15", clase = "Part", tamano = {3.4306211663240918, 3.173256237966404, 3.4306211663240918}, posicion = {69.65039845857643, -1.4630934190792901, -16.29515880076547}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca16", clase = "Part", tamano = {3.6130038634004764, 2.6956592883599573, 3.6130038634004764}, posicion = {75.68677463280666, -1.44839318766142, -12.198596206792551}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Espuma2", clase = "Part", tamano = {0.5, 41, 41}, posicion = {63, -4.55, 0}, color = {240, 250, 255}, material = "SmoothPlastic", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0.45, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Playa", clase = "Part", tamano = {30, 2, 30}, posicion = {63, 0, 0}, color = {246, 226, 172}, material = "Sand", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {52, 2.2, -11}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 6}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco2", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {52.35, 4.45, -11}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 11}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco3", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {52.86, 6.7, -11}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 16}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco4", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {53.53, 8.95, -11}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 21}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco5", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {54.36, 11.2, -11}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 26}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cocos", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {55.35, 12.85, -11}, color = {96, 72, 40}, material = "Wood", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja", clase = "Part", tamano = {7.6, 0.35, 2.0}, posicion = {58.75, 13.75, -11.0}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, 0, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja2", clase = "Part", tamano = {7.6, 0.35, 2.0}, posicion = {57.48968932956945, 13.439141615417212, -8.3577037310463}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -51, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja3", clase = "Part", tamano = {7.6, 0.35, 2.0}, posicion = {54.64310025121962, 13.358740959706477, -7.674298157505061}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -102, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja4", clase = "Part", tamano = {7.6, 0.35, 2.0}, posicion = {52.32057781775955, 13.568403800104182, -9.45643230088554}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -153, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja5", clase = "Part", tamano = {7.6, 0.35, 2.0}, posicion = {52.24394544401516, 13.58730534276968, -12.382904586457721}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -204, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja6", clase = "Part", tamano = {7.6, 0.35, 2.0}, posicion = {54.47001524665143, 13.363629669484373, -14.284147809382832}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -255, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja7", clase = "Part", tamano = {7.6, 0.35, 2.0}, posicion = {57.348469857794406, 13.42639320225002, -13.750657780874821}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -306, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja8", clase = "Part", tamano = {7.6, 0.35, 2.0}, posicion = {58.745340418165554, 13.729065617502823, -11.17794225122601}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -357, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco6", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {74, 2.2, 11}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, -6}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco7", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {73.615, 4.675, 11}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, -11}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco8", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {73.05399999999999, 7.15, 11}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, -16}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco9", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {72.317, 9.625, 11}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, -21}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco10", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {71.404, 12.1, 11}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, -26}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cocos2", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {70.315, 13.975, 11}, color = {96, 72, 40}, material = "Wood", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja9", clase = "Part", tamano = {8.36, 0.35, 2.0}, posicion = {74.05499999999999, 14.875, 11.0}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, 0, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja10", clase = "Part", tamano = {8.36, 0.35, 2.0}, posicion = {72.66865826252639, 14.564141615417212, 13.906525895849072}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -51, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja11", clase = "Part", tamano = {8.36, 0.35, 2.0}, posicion = {69.53741027634157, 14.483740959706477, 14.658272026744434}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -102, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja12", clase = "Part", tamano = {8.36, 0.35, 2.0}, posicion = {66.9826355995355, 14.693403800104182, 12.697924469025905}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -153, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja13", clase = "Part", tamano = {8.36, 0.35, 2.0}, posicion = {66.89833998841667, 14.71230534276968, 9.478804954896507}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -204, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja14", clase = "Part", tamano = {8.36, 0.35, 2.0}, posicion = {69.34701677131658, 14.488629669484373, 7.387437409678885}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -255, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja15", clase = "Part", tamano = {8.36, 0.35, 2.0}, posicion = {72.51331684357385, 14.55139320225002, 7.974276441037696}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -306, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja16", clase = "Part", tamano = {8.36, 0.35, 2.0}, posicion = {74.0498744599821, 14.854065617502823, 10.804263523651388}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -357, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco11", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {70, 2.2, -13}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 6}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco12", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {70.2975, 4.1125, -13}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 11}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco13", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {70.731, 6.0249999999999995, -13}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 16}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco14", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {71.3005, 7.937499999999999, -13}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 21}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco15", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {72.006, 9.849999999999998, -13}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 26}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cocos3", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {72.8475, 11.162499999999998, -13}, color = {96, 72, 40}, material = "Wood", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja17", clase = "Part", tamano = {6.46, 0.35, 2.0}, posicion = {75.7375, 12.062499999999998, -13.0}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, 0, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja18", clase = "Part", tamano = {6.46, 0.35, 2.0}, posicion = {74.66623593013402, 11.75164161541721, -10.754048171389353}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -51, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja19", clase = "Part", tamano = {6.46, 0.35, 2.0}, posicion = {72.24663521353668, 11.671240959706475, -10.173153433879301}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -102, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja20", clase = "Part", tamano = {6.46, 0.35, 2.0}, posicion = {70.27249114509561, 11.88090380010418, -11.687967455752709}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -153, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja21", clase = "Part", tamano = {6.46, 0.35, 2.0}, posicion = {70.20735362741289, 11.899805342769678, -14.175468898489063}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -204, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja22", clase = "Part", tamano = {6.46, 0.35, 2.0}, posicion = {72.09951295965371, 11.676129669484371, -15.791525637975408}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -255, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja23", clase = "Part", tamano = {6.46, 0.35, 2.0}, posicion = {74.54619937912524, 11.738893202250019, -15.338059113743599}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -306, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja24", clase = "Part", tamano = {6.46, 0.35, 2.0}, posicion = {75.73353935544071, 12.04156561750282, -13.151250913542109}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -357, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco16", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {55, 2.2, 12.5}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, -6}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco17", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {54.685, 4.225, 12.5}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, -11}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco18", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {54.226, 6.25, 12.5}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, -16}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco19", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {53.623, 8.274999999999999, 12.5}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, -21}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco20", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {52.876, 10.299999999999999, 12.5}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, -26}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cocos4", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {51.985, 11.725, 12.5}, color = {96, 72, 40}, material = "Wood", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja25", clase = "Part", tamano = {6.84, 0.35, 2.0}, posicion = {55.045, 12.625, 12.5}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, 0, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja26", clase = "Part", tamano = {6.84, 0.35, 2.0}, posicion = {53.910720396612504, 12.314141615417212, 14.87806664205833}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -51, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja27", clase = "Part", tamano = {6.84, 0.35, 2.0}, posicion = {51.348790226097655, 12.233740959706477, 15.493131658245446}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -102, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja28", clase = "Part", tamano = {6.84, 0.35, 2.0}, posicion = {49.258520035983594, 12.443403800104182, 13.889210929203013}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -153, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja29", clase = "Part", tamano = {6.84, 0.35, 2.0}, posicion = {49.18955089961364, 12.46230534276968, 11.255385872188052}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -204, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja30", clase = "Part", tamano = {6.84, 0.35, 2.0}, posicion = {51.19301372198628, 12.238629669484373, 9.544266971555452}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -255, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja31", clase = "Part", tamano = {6.84, 0.35, 2.0}, posicion = {53.783622872014966, 12.30139320225002, 10.024407997212661}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -306, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja32", clase = "Part", tamano = {6.84, 0.35, 2.0}, posicion = {55.040806376348996, 12.604065617502823, 12.33985197389659}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -357, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "SombrillaPoste", clase = "Part", tamano = {0.4, 6.4, 0.4}, posicion = {58, 4.2, -13.5}, color = {240, 240, 240}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 9}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Sombrilla", clase = "Part", tamano = {8.6, 1.5, 8.6}, posicion = {58.6, 7.6, -13.5}, color = {255, 105, 120}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {0, 0, 99}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Toalla", clase = "Part", tamano = {5.4, 0.22, 3.2}, posicion = {58, 1.15, -10.9}, color = {255, 255, 255}, material = "Fabric", colision = false, forma = nil, rotacion = {0, 18, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "SombrillaPoste2", clase = "Part", tamano = {0.4, 6.4, 0.4}, posicion = {73, 4.2, 13.5}, color = {240, 240, 240}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 9}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Sombrilla2", clase = "Part", tamano = {8.6, 1.5, 8.6}, posicion = {73.6, 7.6, 13.5}, color = {80, 190, 235}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {0, 0, 99}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Toalla2", clase = "Part", tamano = {5.4, 0.22, 3.2}, posicion = {73, 1.15, 16.1}, color = {255, 255, 255}, material = "Fabric", colision = false, forma = nil, rotacion = {0, 18, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca17", clase = "Part", tamano = {1.6010943919704133, 1.4965758975655385, 1.6010943919704133}, posicion = {61.37951724994982, 1.4, 10.866444938807208}, color = {176, 168, 156}, material = "Sandstone", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Concha", clase = "Part", tamano = {0.9, 0.55, 0.9}, posicion = {74.84443620216973, 1.25, 2.8107690267625465}, color = {255, 240, 220}, material = "Marble", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca18", clase = "Part", tamano = {2.456172152466196, 2.236943107910432, 2.456172152466196}, posicion = {65.17842025514338, 1.4, -10.762127343992583}, color = {176, 168, 156}, material = "Sandstone", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Concha2", clase = "Part", tamano = {0.9, 0.55, 0.9}, posicion = {50.156562008397444, 1.25, 4.392582837936693}, color = {255, 240, 220}, material = "Marble", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca19", clase = "Part", tamano = {2.0455197799536027, 1.542915985731837, 2.0455197799536027}, posicion = {52.58886978414039, 1.4, -11.619536113744495}, color = {176, 168, 156}, material = "Sandstone", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Concha3", clase = "Part", tamano = {0.9, 0.55, 0.9}, posicion = {51.92525239699993, 1.25, 1.0795679024845501}, color = {210, 190, 255}, material = "Marble", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca20", clase = "Part", tamano = {2.283138892924202, 2.2417821393159194, 2.283138892924202}, posicion = {55.238018665143734, 1.4, 13.0185474524514}, color = {176, 168, 156}, material = "Sandstone", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Concha4", clase = "Part", tamano = {0.9, 0.55, 0.9}, posicion = {65.96198637731246, 1.25, -2.029274168148966}, color = {210, 190, 255}, material = "Marble", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca21", clase = "Part", tamano = {2.561630640883165, 2.4906225698498554, 2.561630640883165}, posicion = {69.40264053800476, 1.4, -12.005716982999802}, color = {176, 168, 156}, material = "Sandstone", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Concha5", clase = "Part", tamano = {0.9, 0.55, 0.9}, posicion = {55.43626635145789, 1.25, 11.96836994245134}, color = {210, 190, 255}, material = "Marble", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca22", clase = "Part", tamano = {1.9669015009101158, 1.5535000025655477, 1.9669015009101158}, posicion = {57.402910304080194, 1.4, -14.649398466595184}, color = {176, 168, 156}, material = "Sandstone", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Concha6", clase = "Part", tamano = {0.9, 0.55, 0.9}, posicion = {50.12933571458852, 1.25, -8.290435602283273}, color = {255, 240, 220}, material = "Marble", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca23", clase = "Part", tamano = {2.0146779312768754, 1.7446354761196854, 2.0146779312768754}, posicion = {70.1971357631187, 1.4, 10.194449483421263}, color = {176, 168, 156}, material = "Sandstone", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Concha7", clase = "Part", tamano = {0.9, 0.55, 0.9}, posicion = {66.45893276249792, 1.25, 0.789804136863486}, color = {255, 205, 220}, material = "Marble", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca24", clase = "Part", tamano = {3.1433014047341254, 2.9727054616237454, 3.1433014047341254}, posicion = {52.422034981430656, 1.4, -11.140409764751224}, color = {176, 168, 156}, material = "Sandstone", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Concha8", clase = "Part", tamano = {0.9, 0.55, 0.9}, posicion = {62.94054777792337, 1.25, -9.278556227781152}, color = {255, 240, 220}, material = "Marble", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca25", clase = "Part", tamano = {3.037665156484123, 2.3998157964784963, 3.037665156484123}, posicion = {70.75397916210642, 1.4, 10.072858903668704}, color = {176, 168, 156}, material = "Sandstone", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Concha9", clase = "Part", tamano = {0.9, 0.55, 0.9}, posicion = {70.93203395183971, 1.25, 9.006906525671354}, color = {255, 205, 220}, material = "Marble", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Arbusto5", clase = "Part", tamano = {2.8800000000000003, 2.16, 2.8800000000000003}, posicion = {50, 2.0, -7}, color = {90, 200, 120}, material = "LeafyGrass", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Arbusto6", clase = "Part", tamano = {1.92, 1.52, 1.92}, posicion = {51.2, 1.76, -6.2}, color = {90, 200, 120}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaPoste5", clase = "Part", tamano = {0.7, 4.6, 0.7}, posicion = {50, 3.3, -5}, color = {96, 64, 38}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaCopa5", clase = "Part", tamano = {1.5, 0.8, 1.5}, posicion = {50, 5.8, -5}, color = {70, 70, 80}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlama5", clase = "Part", tamano = {1.5, 2.0, 1.5}, posicion = {50, 6.8, -5}, color = {255, 176, 66}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = { color = {255, 170, 80}, brillo = 1.6, rango = 15 }, fx = "fuego" },
	{ carpeta = "Decoracion", nombre = "AntorchaPoste6", clase = "Part", tamano = {0.7, 4.6, 0.7}, posicion = {76, 3.3, 5}, color = {96, 64, 38}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaCopa6", clase = "Part", tamano = {1.5, 0.8, 1.5}, posicion = {76, 5.8, 5}, color = {70, 70, 80}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlama6", clase = "Part", tamano = {1.5, 2.0, 1.5}, posicion = {76, 6.8, 5}, color = {255, 176, 66}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = { color = {255, 170, 80}, brillo = 1.6, rango = 15 }, fx = "fuego" },
	{ carpeta = "Plataformas", nombre = "IslaSuperficie3", clase = "Part", tamano = {2.4, 38, 38}, posicion = {125, 1.8, 0}, color = {62, 172, 92}, material = "Grass", colision = true, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaBorde3", clase = "Part", tamano = {2.0, 41.4, 41.4}, posicion = {125, 0.3999999999999999, 0}, color = {116, 92, 64}, material = "Ground", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono11", clase = "Part", tamano = {3.2, 32.15384615384615, 32.15384615384615}, posicion = {124.71167618591056, -2.0, 0.585878586929069}, color = {92, 98, 88}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono12", clase = "Part", tamano = {3.2, 26.307692307692307, 26.307692307692307}, posicion = {124.88922419082041, -5.1, -0.7961868212394814}, color = {78, 84, 74}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono13", clase = "Part", tamano = {3.2, 20.46153846153846, 20.46153846153846}, posicion = {125.86499990835293, -8.2, -0.3951471843880425}, color = {92, 98, 88}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono14", clase = "Part", tamano = {3.2, 14.615384615384613, 14.615384615384613}, posicion = {125.21963556742841, -11.3, 0.6027246266699371}, color = {78, 84, 74}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono15", clase = "Part", tamano = {3.2, 8.769230769230768, 8.769230769230768}, posicion = {124.58739982020003, -14.4, 0.21214626596355157}, color = {92, 98, 88}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca26", clase = "Part", tamano = {3.03342499619559, 2.621443175993564, 3.03342499619559}, posicion = {140.58085807389952, 1.654427097335495, 11.891041236199651}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca27", clase = "Part", tamano = {4.473388722673305, 3.4633020427273986, 4.473388722673305}, posicion = {132.96659698228032, 0.997060370803188, 17.907912567407795}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca28", clase = "Part", tamano = {3.0615364355239825, 2.606456375065855, 3.0615364355239825}, posicion = {121.14421251808263, 1.3952129061885485, 19.216995157783884}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca29", clase = "Part", tamano = {3.944390422822476, 3.9041558950219604, 3.944390422822476}, posicion = {110.6251875977191, 0.7682429620864295, 13.32384210350871}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca30", clase = "Part", tamano = {3.0270708931092702, 2.431168392385565, 3.0270708931092702}, posicion = {109.8449937579749, 1.5153563802412573, -12.429231102694189}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca31", clase = "Part", tamano = {3.315843173603015, 2.9950161256824805, 3.315843173603015}, posicion = {120.3177893354649, 0.6459934198855439, -19.03252225252643}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca32", clase = "Part", tamano = {4.121008201720789, 2.958986878250933, 4.121008201720789}, posicion = {129.53746270626988, 1.170360308998427, -19.067549191996594}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca33", clase = "Part", tamano = {2.721643614111056, 2.652291316857856, 2.721643614111056}, posicion = {142.14787549535194, 0.81086869532098, -9.492647997050604}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Espuma3", clase = "Part", tamano = {0.5, 45, 45}, posicion = {125, -4.55, 0}, color = {240, 250, 255}, material = "SmoothPlastic", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0.45, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Bosque", clase = "Part", tamano = {34, 2, 34}, posicion = {125, 2, 0}, color = {62, 172, 92}, material = "Grass", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PiedraCamino12", clase = "Part", tamano = {0.35, 3.517337824556145, 3.517337824556145}, posicion = {110.93050756837005, 3.18, 0.13029249487303285}, color = {168, 162, 158}, material = "Cobblestone", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PiedraCamino13", clase = "Part", tamano = {0.35, 3.4926791263997954, 3.4926791263997954}, posicion = {114.77522468198745, 3.18, 0.01298939837670654}, color = {168, 162, 158}, material = "Cobblestone", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PiedraCamino14", clase = "Part", tamano = {0.35, 3.5960883157637964, 3.5960883157637964}, posicion = {117.67547862485935, 3.18, 0.4903385254629917}, color = {168, 162, 158}, material = "Cobblestone", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PiedraCamino15", clase = "Part", tamano = {0.35, 3.3713917733990604, 3.3713917733990604}, posicion = {121.4989449336217, 3.18, 0.1211926251402966}, color = {168, 162, 158}, material = "Cobblestone", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PiedraCamino16", clase = "Part", tamano = {0.35, 3.3750728905508827, 3.3750728905508827}, posicion = {124.88630383964143, 3.18, -0.16561736123004434}, color = {168, 162, 158}, material = "Cobblestone", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PiedraCamino17", clase = "Part", tamano = {0.35, 3.3893014803758335, 3.3893014803758335}, posicion = {128.8783638112377, 3.18, 0.23740635091373863}, color = {168, 162, 158}, material = "Cobblestone", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PiedraCamino18", clase = "Part", tamano = {0.35, 2.601164032450927, 2.601164032450927}, posicion = {131.71616274011046, 3.18, 0.4792328736767075}, color = {168, 162, 158}, material = "Cobblestone", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PiedraCamino19", clase = "Part", tamano = {0.35, 2.707884117094251, 2.707884117094251}, posicion = {135.22120411668465, 3.18, 0.12094556426332981}, color = {168, 162, 158}, material = "Cobblestone", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PiedraCamino20", clase = "Part", tamano = {0.35, 3.211920516303428, 3.211920516303428}, posicion = {138.7409807026279, 3.18, 0.43798872047461257}, color = {168, 162, 158}, material = "Cobblestone", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tronco3", clase = "Part", tamano = {1.9800000000000002, 7.15, 1.9800000000000002}, posicion = {112, 6.5200000000000005, -12}, color = {110, 76, 46}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Rama3", clase = "Part", tamano = {0.8, 3.74, 0.8}, posicion = {113.21, 9.82, -12}, color = {110, 76, 46}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, -38}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa7", clase = "Part", tamano = {8.14, 7.040000000000001, 8.14}, posicion = {112, 13.12, -12}, color = {39, 174, 96}, material = "LeafyGrass", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa8", clase = "Part", tamano = {5.28, 4.620000000000001, 5.28}, posicion = {114.86, 11.36, -10.46}, color = {34, 160, 84}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa9", clase = "Part", tamano = {4.620000000000001, 4.18, 4.620000000000001}, posicion = {109.36, 11.8, -13.76}, color = {52, 188, 104}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tronco4", clase = "Part", tamano = {2.25, 8.125, 2.25}, posicion = {138, 7.0, 12}, color = {110, 76, 46}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Rama4", clase = "Part", tamano = {0.8, 4.25, 0.8}, posicion = {139.375, 10.75, 12}, color = {110, 76, 46}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, -38}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa10", clase = "Part", tamano = {9.25, 8.0, 9.25}, posicion = {138, 14.5, 12}, color = {34, 160, 84}, material = "LeafyGrass", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa11", clase = "Part", tamano = {6.0, 5.25, 6.0}, posicion = {141.25, 12.5, 13.75}, color = {52, 188, 104}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa12", clase = "Part", tamano = {5.25, 4.75, 5.25}, posicion = {135.0, 13.0, 10.0}, color = {28, 146, 76}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tronco5", clase = "Part", tamano = {1.62, 5.8500000000000005, 1.62}, posicion = {114, 5.880000000000001, 13}, color = {110, 76, 46}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Rama5", clase = "Part", tamano = {0.8, 3.06, 0.8}, posicion = {114.99, 8.58, 13}, color = {110, 76, 46}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, -38}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa13", clase = "Part", tamano = {6.66, 5.760000000000001, 6.66}, posicion = {114, 11.28, 13}, color = {52, 188, 104}, material = "LeafyGrass", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa14", clase = "Part", tamano = {4.32, 3.7800000000000002, 4.32}, posicion = {116.34, 9.84, 14.26}, color = {28, 146, 76}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa15", clase = "Part", tamano = {3.7800000000000002, 3.42, 3.7800000000000002}, posicion = {111.84, 10.2, 11.56}, color = {39, 174, 96}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tronco6", clase = "Part", tamano = {1.8, 6.5, 1.8}, posicion = {140, 6.2, -13}, color = {110, 76, 46}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Rama6", clase = "Part", tamano = {0.8, 3.4, 0.8}, posicion = {141.1, 9.2, -13}, color = {110, 76, 46}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, -38}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa16", clase = "Part", tamano = {7.4, 6.4, 7.4}, posicion = {140, 12.2, -13}, color = {28, 146, 76}, material = "LeafyGrass", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa17", clase = "Part", tamano = {4.8, 4.2, 4.8}, posicion = {142.6, 10.6, -11.6}, color = {39, 174, 96}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa18", clase = "Part", tamano = {4.2, 3.8, 4.2}, posicion = {137.6, 11.0, -14.6}, color = {34, 160, 84}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tronco7", clase = "Part", tamano = {1.53, 5.5249999999999995, 1.53}, posicion = {125, 5.720000000000001, -15}, color = {110, 76, 46}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Rama7", clase = "Part", tamano = {0.8, 2.8899999999999997, 0.8}, posicion = {125.935, 8.27, -15}, color = {110, 76, 46}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, -38}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa19", clase = "Part", tamano = {6.29, 5.44, 6.29}, posicion = {125, 10.82, -15}, color = {39, 174, 96}, material = "LeafyGrass", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa20", clase = "Part", tamano = {4.08, 3.57, 4.08}, posicion = {127.21, 9.46, -13.81}, color = {34, 160, 84}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa21", clase = "Part", tamano = {3.57, 3.23, 3.57}, posicion = {122.96, 9.8, -16.36}, color = {52, 188, 104}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tronco8", clase = "Part", tamano = {2.07, 7.475, 2.07}, posicion = {125, 6.68, 15.5}, color = {110, 76, 46}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Rama8", clase = "Part", tamano = {0.8, 3.9099999999999997, 0.8}, posicion = {126.265, 10.129999999999999, 15.5}, color = {110, 76, 46}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, -38}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa22", clase = "Part", tamano = {8.51, 7.359999999999999, 8.51}, posicion = {125, 13.579999999999998, 15.5}, color = {34, 160, 84}, material = "LeafyGrass", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa23", clase = "Part", tamano = {5.52, 4.83, 5.52}, posicion = {127.99, 11.739999999999998, 17.11}, color = {52, 188, 104}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa24", clase = "Part", tamano = {4.83, 4.369999999999999, 4.83}, posicion = {122.24, 12.2, 13.66}, color = {28, 146, 76}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tronco9", clase = "Part", tamano = {1.35, 4.875, 1.35}, posicion = {133, 5.4, -14.5}, color = {110, 76, 46}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Rama9", clase = "Part", tamano = {0.8, 2.55, 0.8}, posicion = {133.825, 7.65, -14.5}, color = {110, 76, 46}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, -38}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa25", clase = "Part", tamano = {5.550000000000001, 4.800000000000001, 5.550000000000001}, posicion = {133, 9.899999999999999, -14.5}, color = {52, 188, 104}, material = "LeafyGrass", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa26", clase = "Part", tamano = {3.5999999999999996, 3.1500000000000004, 3.5999999999999996}, posicion = {134.95, 8.7, -13.45}, color = {28, 146, 76}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa27", clase = "Part", tamano = {3.1500000000000004, 2.8499999999999996, 3.1500000000000004}, posicion = {131.2, 9.0, -15.7}, color = {39, 174, 96}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "HongoTallo", clase = "Part", tamano = {0.9, 1.5, 0.9}, posicion = {118.41182696227919, 3.75, -10.542730343037883}, color = {245, 238, 224}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "HongoSombrero", clase = "Part", tamano = {2.5, 1.5, 2.5}, posicion = {118.41182696227919, 4.8, -10.542730343037883}, color = {170, 90, 255}, material = "SmoothPlastic", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "HongoTallo2", clase = "Part", tamano = {0.9, 1.5, 0.9}, posicion = {122.32602311634601, 3.75, 8.411736147315654}, color = {245, 238, 224}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "HongoSombrero2", clase = "Part", tamano = {2.5, 1.5, 2.5}, posicion = {122.32602311634601, 4.8, 8.411736147315654}, color = {170, 90, 255}, material = "SmoothPlastic", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "HongoTallo3", clase = "Part", tamano = {0.9, 1.5, 0.9}, posicion = {122.1211649022366, 3.75, -13.8551459440616}, color = {245, 238, 224}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "HongoSombrero3", clase = "Part", tamano = {2.5, 1.5, 2.5}, posicion = {122.1211649022366, 4.8, -13.8551459440616}, color = {170, 90, 255}, material = "SmoothPlastic", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "HongoTallo4", clase = "Part", tamano = {0.9, 1.5, 0.9}, posicion = {120.8877722197613, 3.75, -8.838661208989741}, color = {245, 238, 224}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "HongoSombrero4", clase = "Part", tamano = {2.5, 1.5, 2.5}, posicion = {120.8877722197613, 4.8, -8.838661208989741}, color = {232, 70, 70}, material = "SmoothPlastic", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "HongoTallo5", clase = "Part", tamano = {0.9, 1.5, 0.9}, posicion = {111.14274402331085, 3.75, 11.2046376875478}, color = {245, 238, 224}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "HongoSombrero5", clase = "Part", tamano = {2.5, 1.5, 2.5}, posicion = {111.14274402331085, 4.8, 11.2046376875478}, color = {255, 150, 70}, material = "SmoothPlastic", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "HongoTallo6", clase = "Part", tamano = {0.9, 1.5, 0.9}, posicion = {124.68034669175077, 3.75, -13.755552074135396}, color = {245, 238, 224}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "HongoSombrero6", clase = "Part", tamano = {2.5, 1.5, 2.5}, posicion = {124.68034669175077, 4.8, -13.755552074135396}, color = {232, 70, 70}, material = "SmoothPlastic", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "HongoTallo7", clase = "Part", tamano = {0.9, 1.5, 0.9}, posicion = {125.03129462877604, 3.75, -13.587426915553497}, color = {245, 238, 224}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "HongoSombrero7", clase = "Part", tamano = {2.5, 1.5, 2.5}, posicion = {125.03129462877604, 4.8, -13.587426915553497}, color = {232, 70, 70}, material = "SmoothPlastic", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "HongoTallo8", clase = "Part", tamano = {0.9, 1.5, 0.9}, posicion = {125.40882260483079, 3.75, 14.249261622114993}, color = {245, 238, 224}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "HongoSombrero8", clase = "Part", tamano = {2.5, 1.5, 2.5}, posicion = {125.40882260483079, 4.8, 14.249261622114993}, color = {170, 90, 255}, material = "SmoothPlastic", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo15", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {137.08419721342597, 3.65, 7.470811328115346}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor15", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {137.08419721342597, 4.45, 7.470811328115346}, color = {255, 110, 170}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo16", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {120.35341351006457, 3.65, -11.974776638300593}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor16", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {120.35341351006457, 4.45, -11.974776638300593}, color = {255, 220, 90}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo17", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {118.70834216527433, 3.65, -12.572853548699161}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor17", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {118.70834216527433, 4.45, -12.572853548699161}, color = {255, 220, 90}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo18", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {122.60224911223818, 3.65, 15.388543047616452}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor18", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {122.60224911223818, 4.45, 15.388543047616452}, color = {255, 220, 90}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo19", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {112.30082251075264, 3.65, -11.377145830403606}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor19", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {112.30082251075264, 4.45, -11.377145830403606}, color = {255, 110, 170}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo20", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {111.58337991785774, 3.65, 14.942463899087551}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor20", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {111.58337991785774, 4.45, 14.942463899087551}, color = {255, 110, 170}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo21", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {115.19491581775367, 3.65, -8.559936831306825}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor21", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {115.19491581775367, 4.45, -8.559936831306825}, color = {255, 220, 90}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo22", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {137.73020193814122, 3.65, -15.6716043703225}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor22", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {137.73020193814122, 4.45, -15.6716043703225}, color = {190, 150, 255}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo23", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {132.7801071434966, 3.65, -7.840006417218784}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor23", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {132.7801071434966, 4.45, -7.840006417218784}, color = {255, 220, 90}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo24", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {121.42028850346237, 3.65, -11.394067581536675}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor24", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {121.42028850346237, 4.45, -11.394067581536675}, color = {255, 110, 170}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo25", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {131.10027917173772, 3.65, 9.767335222099302}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor25", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {131.10027917173772, 4.45, 9.767335222099302}, color = {190, 150, 255}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo26", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {129.09116037853462, 3.65, 14.9589799827742}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor26", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {129.09116037853462, 4.45, 14.9589799827742}, color = {255, 220, 90}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo27", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {125.02993665680471, 3.65, -12.235624089317621}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor27", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {125.02993665680471, 4.45, -12.235624089317621}, color = {255, 110, 170}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo28", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {111.2318723243942, 3.65, 14.860267582218059}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor28", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {111.2318723243942, 4.45, 14.860267582218059}, color = {255, 110, 170}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo29", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {131.99812756669382, 3.65, -15.085438826231293}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor29", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {131.99812756669382, 4.45, -15.085438826231293}, color = {255, 110, 170}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo30", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {136.41756313519343, 3.65, -6.657715961836147}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor30", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {136.41756313519343, 4.45, -6.657715961836147}, color = {255, 110, 170}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo31", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {125.87227731163915, 3.65, 14.538176727338103}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor31", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {125.87227731163915, 4.45, 14.538176727338103}, color = {190, 150, 255}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo32", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {125.75935537219577, 3.65, -8.073430650926989}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor32", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {125.75935537219577, 4.45, -8.073430650926989}, color = {255, 220, 90}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Niebla", clase = "Part", tamano = {13, 2.6, 9}, posicion = {123.33977058870332, 4.6, -9.34798403733922}, color = {235, 248, 240}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.78, luz = nil, fx = "niebla" },
	{ carpeta = "Decoracion", nombre = "Niebla2", clase = "Part", tamano = {13, 2.6, 9}, posicion = {132.86475486893937, 4.6, 13.892754456329351}, color = {235, 248, 240}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.78, luz = nil, fx = "niebla" },
	{ carpeta = "Decoracion", nombre = "Niebla3", clase = "Part", tamano = {13, 2.6, 9}, posicion = {135.42745129530135, 4.6, -11.885986080438538}, color = {235, 248, 240}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.78, luz = nil, fx = "niebla" },
	{ carpeta = "Decoracion", nombre = "Niebla4", clase = "Part", tamano = {13, 2.6, 9}, posicion = {138.08030195018318, 4.6, 8.23394954770177}, color = {235, 248, 240}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.78, luz = nil, fx = "niebla" },
	{ carpeta = "Decoracion", nombre = "Niebla5", clase = "Part", tamano = {13, 2.6, 9}, posicion = {111.31753850730338, 4.6, 11.6227572137858}, color = {235, 248, 240}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.78, luz = nil, fx = "niebla" },
	{ carpeta = "Decoracion", nombre = "Niebla6", clase = "Part", tamano = {13, 2.6, 9}, posicion = {124.77607845611445, 4.6, 11.920790199394077}, color = {235, 248, 240}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.78, luz = nil, fx = "niebla" },
	{ carpeta = "Decoracion", nombre = "Arbusto7", clase = "Part", tamano = {3.6, 2.7, 3.6}, posicion = {116, 4.25, -7}, color = {46, 180, 100}, material = "LeafyGrass", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Arbusto8", clase = "Part", tamano = {2.4, 1.9, 2.4}, posicion = {117.5, 3.95, -6.2}, color = {46, 180, 100}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Arbusto9", clase = "Part", tamano = {3.6, 2.7, 3.6}, posicion = {134, 4.25, 7}, color = {46, 180, 100}, material = "LeafyGrass", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Arbusto10", clase = "Part", tamano = {2.4, 1.9, 2.4}, posicion = {135.5, 3.95, 7.8}, color = {46, 180, 100}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaPoste7", clase = "Part", tamano = {0.7, 4.6, 0.7}, posicion = {110, 5.3, -5}, color = {96, 64, 38}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaCopa7", clase = "Part", tamano = {1.5, 0.8, 1.5}, posicion = {110, 7.8, -5}, color = {70, 70, 80}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlama7", clase = "Part", tamano = {1.5, 2.0, 1.5}, posicion = {110, 8.8, -5}, color = {255, 176, 66}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = { color = {255, 170, 80}, brillo = 1.6, rango = 15 }, fx = "fuego" },
	{ carpeta = "Decoracion", nombre = "AntorchaPoste8", clase = "Part", tamano = {0.7, 4.6, 0.7}, posicion = {140, 5.3, 5}, color = {96, 64, 38}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaCopa8", clase = "Part", tamano = {1.5, 0.8, 1.5}, posicion = {140, 7.8, 5}, color = {70, 70, 80}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlama8", clase = "Part", tamano = {1.5, 2.0, 1.5}, posicion = {140, 8.8, 5}, color = {255, 176, 66}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = { color = {255, 170, 80}, brillo = 1.6, rango = 15 }, fx = "fuego" },
	{ carpeta = "Plataformas", nombre = "IslaSuperficie4", clase = "Part", tamano = {2.4, 38, 38}, posicion = {189, 3.8, 0}, color = {74, 68, 80}, material = "Basalt", colision = true, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaBorde4", clase = "Part", tamano = {2.0, 41.4, 41.4}, posicion = {189, 2.4, 0}, color = {88, 80, 92}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono16", clase = "Part", tamano = {3.2, 32.15384615384615, 32.15384615384615}, posicion = {188.93025828731584, 0.0, 0.9733754969644399}, color = {58, 52, 66}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono17", clase = "Part", tamano = {3.2, 26.307692307692307, 26.307692307692307}, posicion = {188.05193836813305, -3.1, 0.40390455961844873}, color = {44, 38, 52}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono18", clase = "Part", tamano = {3.2, 20.46153846153846, 20.46153846153846}, posicion = {189.25086388979022, -6.2, 0.678390960521513}, color = {58, 52, 66}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono19", clase = "Part", tamano = {3.2, 14.615384615384613, 14.615384615384613}, posicion = {189.20718442486995, -9.3, -0.7245744091536503}, color = {44, 38, 52}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono20", clase = "Part", tamano = {3.2, 8.769230769230768, 8.769230769230768}, posicion = {188.00281643360827, -12.4, -0.48107428428784393}, color = {58, 52, 66}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca34", clase = "Part", tamano = {4.556146583105241, 4.439356394838155, 4.556146583105241}, posicion = {206.2020537505827, 3.5497978975283804, 9.394112345616453}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca35", clase = "Part", tamano = {4.009347856767326, 2.8095815733610334, 4.009347856767326}, posicion = {196.8727535653306, 3.1026340027225503, 17.949366320279225}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca36", clase = "Part", tamano = {2.8604605114375437, 2.3041559288631452, 2.8604605114375437}, posicion = {183.80025549833135, 3.3262031065076205, 18.897689200464878}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca37", clase = "Part", tamano = {3.0812903527698485, 2.4526383072131908, 3.0812903527698485}, posicion = {172.7024598544526, 3.661707805825473, 10.88807536731222}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca38", clase = "Part", tamano = {2.7398314349261614, 2.5998445390234335, 2.7398314349261614}, posicion = {174.67227448129177, 3.352073361820816, -13.374463782169244}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca39", clase = "Part", tamano = {2.9322611806868255, 2.2740405386333595, 2.9322611806868255}, posicion = {184.10331388480108, 3.381935703806172, -18.978473729181125}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca40", clase = "Part", tamano = {3.25673474808107, 2.438370444372556, 3.25673474808107}, posicion = {195.62420571474792, 3.0336934647375347, -18.446677170935182}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca41", clase = "Part", tamano = {4.101727884608724, 3.8057207613353694, 4.101727884608724}, posicion = {205.63487874516633, 3.4072934310362637, -10.365365846588027}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Espuma4", clase = "Part", tamano = {0.5, 45, 45}, posicion = {189, -4.55, 0}, color = {240, 250, 255}, material = "SmoothPlastic", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0.45, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Volcan", clase = "Part", tamano = {34, 2, 34}, posicion = {189, 4, 0}, color = {74, 68, 80}, material = "Basalt", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "ConoVolcan", clase = "Part", tamano = {3.4, 30.0, 30.0}, posicion = {189, 6.2, -25}, color = {66, 60, 74}, material = "Basalt", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "ConoVolcan2", clase = "Part", tamano = {3.4, 25.4, 25.4}, posicion = {189, 8.9, -25}, color = {62, 56, 70}, material = "Basalt", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "ConoVolcan3", clase = "Part", tamano = {3.4, 20.8, 20.8}, posicion = {189, 11.600000000000001, -25}, color = {58, 52, 66}, material = "Basalt", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "ConoVolcan4", clase = "Part", tamano = {3.4, 16.200000000000003, 16.200000000000003}, posicion = {189, 14.3, -25}, color = {54, 48, 62}, material = "Basalt", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "ConoVolcan5", clase = "Part", tamano = {3.4, 11.600000000000001, 11.600000000000001}, posicion = {189, 17.0, -25}, color = {50, 44, 58}, material = "Basalt", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Crater", clase = "Part", tamano = {1.2, 9.5, 9.5}, posicion = {189, 19.6, -25}, color = {255, 92, 36}, material = "Neon", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0.1, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "HumoVolcan", clase = "Part", tamano = {7, 5, 7}, posicion = {189, 23.6, -25}, color = {120, 116, 126}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.55, luz = nil, fx = "ceniza" },
	{ carpeta = "", nombre = "Lava1", clase = "Part", tamano = {10, 1, 10}, posicion = {182, 5.5, -9}, color = {255, 76, 32}, material = "CrackedLava", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0.05, luz = { color = {255, 110, 50}, brillo = 1.8, rango = 18 }, fx = "fuego" },
	{ carpeta = "", nombre = "Lava2", clase = "Part", tamano = {10, 1, 10}, posicion = {196, 5.5, 9}, color = {255, 76, 32}, material = "CrackedLava", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0.05, luz = { color = {255, 110, 50}, brillo = 1.8, rango = 18 }, fx = "fuego" },
	{ carpeta = "Decoracion", nombre = "RioLava", clase = "Part", tamano = {13, 0.5, 2.6}, posicion = {178, 5.25, -13}, color = {255, 104, 40}, material = "Neon", colision = false, forma = nil, rotacion = {0, 24, 0}, transparencia = 0.08, luz = { color = {255, 120, 55}, brillo = 1.4, rango = 14 }, fx = "fuego" },
	{ carpeta = "Decoracion", nombre = "RioLava2", clase = "Part", tamano = {13, 0.5, 2.6}, posicion = {200, 5.25, 13}, color = {255, 104, 40}, material = "Neon", colision = false, forma = nil, rotacion = {0, -30, 0}, transparencia = 0.08, luz = { color = {255, 120, 55}, brillo = 1.4, rango = 14 }, fx = "fuego" },
	{ carpeta = "Decoracion", nombre = "RioLava3", clase = "Part", tamano = {13, 0.5, 2.6}, posicion = {189, 5.25, 14.5}, color = {255, 104, 40}, material = "Neon", colision = false, forma = nil, rotacion = {0, 8, 0}, transparencia = 0.08, luz = { color = {255, 120, 55}, brillo = 1.4, rango = 14 }, fx = "fuego" },
	{ carpeta = "Decoracion", nombre = "Roca42", clase = "Part", tamano = {2.6665980394201494, 2.3956418785103994, 2.6665980394201494}, posicion = {189.183460684417, 6.2, 10.509101464196007}, color = {62, 56, 72}, material = "Basalt", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca43", clase = "Part", tamano = {3.5230612891726594, 3.2119806413597773, 3.5230612891726594}, posicion = {195.07062584147377, 6.2, -12.204600972060572}, color = {62, 56, 72}, material = "Basalt", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca44", clase = "Part", tamano = {4.8314051743646775, 4.613242963453583, 4.8314051743646775}, posicion = {203.58566524453028, 6.2, -15.404039380691678}, color = {62, 56, 72}, material = "Basalt", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca45", clase = "Part", tamano = {4.854559351390929, 4.043579148331135, 4.854559351390929}, posicion = {177.28187081873602, 6.2, -14.1856845826101}, color = {62, 56, 72}, material = "Basalt", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca46", clase = "Part", tamano = {3.48044086402862, 2.6176793948226553, 3.48044086402862}, posicion = {203.04048131285617, 6.2, 12.445228427240114}, color = {62, 56, 72}, material = "Basalt", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca47", clase = "Part", tamano = {3.87393108929229, 2.8611586199750074, 3.87393108929229}, posicion = {199.2339785710068, 6.2, -14.760495782802163}, color = {62, 56, 72}, material = "Basalt", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca48", clase = "Part", tamano = {4.922541974375142, 4.799258847139806, 4.922541974375142}, posicion = {197.7618097799693, 6.2, -10.511247823458099}, color = {62, 56, 72}, material = "Basalt", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca49", clase = "Part", tamano = {3.570875981740856, 2.8441320045274923, 3.570875981740856}, posicion = {197.45177365129194, 6.2, -9.709669128280481}, color = {62, 56, 72}, material = "Basalt", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca50", clase = "Part", tamano = {4.453343792829912, 3.1869362592967376, 4.453343792829912}, posicion = {182.72578189882805, 6.2, -12.10950743239763}, color = {62, 56, 72}, material = "Basalt", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca51", clase = "Part", tamano = {3.169456499187784, 2.9263681903749714, 3.169456499187784}, posicion = {182.9614206105634, 6.2, 15.491813984541373}, color = {62, 56, 72}, material = "Basalt", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "GemaVolcan", clase = "WedgePart", tamano = {1.92, 2.8800000000000003, 1.92}, posicion = {176, 7.4, 7}, color = {255, 150, 40}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta4", clase = "WedgePart", tamano = {1.36, 1.7600000000000002, 1.36}, posicion = {176, 5.32, 7}, color = {255, 150, 40}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "GemaVolcan2", clase = "WedgePart", tamano = {1.92, 2.8800000000000003, 1.92}, posicion = {202, 7.4, -7}, color = {255, 110, 50}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta5", clase = "WedgePart", tamano = {1.36, 1.7600000000000002, 1.36}, posicion = {202, 5.32, -7}, color = {255, 110, 50}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaPoste9", clase = "Part", tamano = {0.7, 4.6, 0.7}, posicion = {174, 7.3, -5}, color = {96, 64, 38}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaCopa9", clase = "Part", tamano = {1.5, 0.8, 1.5}, posicion = {174, 9.8, -5}, color = {70, 70, 80}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlama9", clase = "Part", tamano = {1.5, 2.0, 1.5}, posicion = {174, 10.8, -5}, color = {255, 176, 66}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = { color = {255, 170, 80}, brillo = 1.6, rango = 15 }, fx = "fuego" },
	{ carpeta = "Decoracion", nombre = "AntorchaPoste10", clase = "Part", tamano = {0.7, 4.6, 0.7}, posicion = {204, 7.3, 5}, color = {96, 64, 38}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaCopa10", clase = "Part", tamano = {1.5, 0.8, 1.5}, posicion = {204, 9.8, 5}, color = {70, 70, 80}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlama10", clase = "Part", tamano = {1.5, 2.0, 1.5}, posicion = {204, 10.8, 5}, color = {255, 176, 66}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = { color = {255, 170, 80}, brillo = 1.6, rango = 15 }, fx = "fuego" },
	{ carpeta = "Plataformas", nombre = "IslaSuperficie5", clase = "Part", tamano = {2.4, 38, 38}, posicion = {253, 5.8, 0}, color = {96, 88, 122}, material = "Slate", colision = true, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaBorde5", clase = "Part", tamano = {2.0, 41.4, 41.4}, posicion = {253, 4.4, 0}, color = {80, 74, 100}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono21", clase = "Part", tamano = {3.2, 32.15384615384615, 32.15384615384615}, posicion = {253.82643152240178, 2.0, -0.4060245322101981}, color = {70, 64, 92}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono22", clase = "Part", tamano = {3.2, 26.307692307692307, 26.307692307692307}, posicion = {252.8659664551362, -1.1, 0.1907717960464832}, color = {56, 50, 78}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono23", clase = "Part", tamano = {3.2, 20.46153846153846, 20.46153846153846}, posicion = {252.9103905237295, -4.2, 0.9096531132938392}, color = {70, 64, 92}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono24", clase = "Part", tamano = {3.2, 14.615384615384613, 14.615384615384613}, posicion = {252.10659803720452, -7.300000000000001, -0.1608831662392669}, color = {56, 50, 78}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono25", clase = "Part", tamano = {3.2, 8.769230769230768, 8.769230769230768}, posicion = {252.98737092024788, -10.4, -0.7297938873028327}, color = {70, 64, 92}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca52", clase = "Part", tamano = {3.260926893310462, 2.644069252580832, 3.260926893310462}, posicion = {268.89963475542004, 4.927939050624956, 11.461309464639694}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca53", clase = "Part", tamano = {4.544145364340794, 3.2862096385734687, 4.544145364340794}, posicion = {259.37258140012534, 5.6058106889372965, 18.535107399170275}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca54", clase = "Part", tamano = {2.7443296435411293, 2.3418652943079565, 2.7443296435411293}, posicion = {248.2243465287357, 4.42846861863694, 19.0092907264422}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca55", clase = "Part", tamano = {3.808826759098175, 2.9554991201281275, 3.808826759098175}, posicion = {236.79080982228277, 4.603613273010733, 11.019172100597924}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca56", clase = "Part", tamano = {3.0557745534991034, 2.320139353389747, 3.0557745534991034}, posicion = {236.06138811073436, 4.851780271915559, -9.86120820512521}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca57", clase = "Part", tamano = {2.827333046664592, 2.031656107379321, 2.827333046664592}, posicion = {245.84101016865196, 4.53007183197467, -18.245790325295733}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca58", clase = "Part", tamano = {4.16902609918947, 3.976002821624231, 4.16902609918947}, posicion = {257.4636279726012, 4.9315627679664225, -19.084968570113283}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca59", clase = "Part", tamano = {2.6122364284385866, 1.8504671411294502, 2.6122364284385866}, posicion = {269.54114614794116, 5.630873152825797, -10.514299030960231}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Espuma5", clase = "Part", tamano = {0.5, 45, 45}, posicion = {253, -4.55, 0}, color = {240, 250, 255}, material = "SmoothPlastic", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0.45, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Cueva", clase = "Part", tamano = {34, 2, 34}, posicion = {253, 6, 0}, color = {96, 88, 122}, material = "Slate", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca60", clase = "Part", tamano = {4.5399672992384605, 3.285442790580945, 4.5399672992384605}, posicion = {257.6172719348965, 6.391997964891596, -15.5}, color = {78, 72, 102}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca61", clase = "Part", tamano = {4.678557687826536, 4.1900976718132705, 4.678557687826536}, posicion = {263.63814517369076, 8.498200410383221, -15.5}, color = {78, 72, 102}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca62", clase = "Part", tamano = {4.954917004590078, 4.892922749037175, 4.954917004590078}, posicion = {266.42604558747166, 11.820564988760253, -15.5}, color = {78, 72, 102}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca63", clase = "Part", tamano = {5.774844773083155, 5.272996014923162, 5.774844773083155}, posicion = {265.13371962503874, 15.349412454129002, -15.5}, color = {78, 72, 102}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca64", clase = "Part", tamano = {5.264183369198846, 4.168064805942733, 5.264183369198846}, posicion = {260.1539100671483, 18.01231262501677, -15.5}, color = {78, 72, 102}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca65", clase = "Part", tamano = {4.434473791843768, 3.499049289689018, 4.434473791843768}, posicion = {253.0, 19.0, -15.5}, color = {78, 72, 102}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca66", clase = "Part", tamano = {5.2549893282076905, 4.738768285237975, 5.2549893282076905}, posicion = {245.84608993285173, 18.01231262501677, -15.5}, color = {78, 72, 102}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca67", clase = "Part", tamano = {5.41817113475413, 3.8978680209167225, 5.41817113475413}, posicion = {240.86628037496124, 15.349412454129002, -15.5}, color = {78, 72, 102}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca68", clase = "Part", tamano = {5.6631135020653645, 5.259282315352065, 5.6631135020653645}, posicion = {239.5739544125283, 11.820564988760252, -15.5}, color = {78, 72, 102}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca69", clase = "Part", tamano = {5.898775814060483, 4.9624849061064955, 5.898775814060483}, posicion = {242.36185482630924, 8.498200410383221, -15.5}, color = {78, 72, 102}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca70", clase = "Part", tamano = {5.682065353135973, 4.246296989200483, 5.682065353135973}, posicion = {248.38272806510346, 6.391997964891595, -15.5}, color = {78, 72, 102}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "CuevaFondo", clase = "Part", tamano = {26, 13, 2.4}, posicion = {253, 12.5, -17.4}, color = {66, 60, 92}, material = "Slate", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Estalactita", clase = "WedgePart", tamano = {1.7, 6.061227319362088, 1.7}, posicion = {259.15554789731306, 19.5, -15.512512673813355}, color = {104, 98, 130}, material = "Rock", colision = false, forma = nil, rotacion = {180, 30, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Estalactita2", clase = "WedgePart", tamano = {1.7, 6.388647310112427, 1.7}, posicion = {257.32927068227144, 19.5, -10.131606575852866}, color = {104, 98, 130}, material = "Rock", colision = false, forma = nil, rotacion = {180, 30, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Estalactita3", clase = "WedgePart", tamano = {1.7, 4.501462391316582, 1.7}, posicion = {248.53158127255602, 19.5, -13.706769471810635}, color = {104, 98, 130}, material = "Rock", colision = false, forma = nil, rotacion = {180, 30, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Estalactita4", clase = "WedgePart", tamano = {1.7, 4.90335139527203, 1.7}, posicion = {243.36184874334467, 19.5, -11.866444871395917}, color = {104, 98, 130}, material = "Rock", colision = false, forma = nil, rotacion = {180, 30, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Estalactita5", clase = "WedgePart", tamano = {1.7, 5.665261763322004, 1.7}, posicion = {242.9338465815622, 19.5, -10.793565761129216}, color = {104, 98, 130}, material = "Rock", colision = false, forma = nil, rotacion = {180, 30, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Estalactita6", clase = "WedgePart", tamano = {1.7, 5.003697910616242, 1.7}, posicion = {259.9725292350664, 19.5, -13.383509670046655}, color = {104, 98, 130}, material = "Rock", colision = false, forma = nil, rotacion = {180, 30, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Estalactita7", clase = "WedgePart", tamano = {1.7, 5.545276963077917, 1.7}, posicion = {260.50266547359126, 19.5, -10.3818569784714}, color = {104, 98, 130}, material = "Rock", colision = false, forma = nil, rotacion = {180, 30, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Estalactita8", clase = "WedgePart", tamano = {1.7, 5.770781972909403, 1.7}, posicion = {247.464271935033, 19.5, -15.287063342204478}, color = {104, 98, 130}, material = "Rock", colision = false, forma = nil, rotacion = {180, 30, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Estalactita9", clase = "WedgePart", tamano = {1.7, 5.5879029160521245, 1.7}, posicion = {262.4923758936216, 19.5, -12.889635552087384}, color = {104, 98, 130}, material = "Rock", colision = false, forma = nil, rotacion = {180, 30, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "GemaCueva", clase = "WedgePart", tamano = {2.332364645148744, 3.4985469677231156, 2.332364645148744}, posicion = {253.94699248602828, 9.6, 10.40904412773455}, color = {176, 96, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = { color = {176, 96, 255}, brillo = 1.1, rango = 11 }, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta6", clase = "WedgePart", tamano = {1.6520916236470269, 2.138000924719682, 1.6520916236470269}, posicion = {253.94699248602828, 7.073271634422194, 10.40904412773455}, color = {176, 96, 255}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "GemaCueva2", clase = "WedgePart", tamano = {2.448892711634237, 3.6733390674513564, 2.448892711634237}, posicion = {249.17733718467792, 9.6, 12.643167061252791}, color = {176, 96, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta7", clase = "WedgePart", tamano = {1.7346323374075847, 2.244818318998051, 1.7346323374075847}, posicion = {249.17733718467792, 6.947032895729576, 12.643167061252791}, color = {176, 96, 255}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "GemaCueva3", clase = "WedgePart", tamano = {2.1508552809052524, 3.226282921357879, 2.1508552809052524}, posicion = {259.26051662694556, 9.6, -14.737641335634667}, color = {176, 96, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = { color = {176, 96, 255}, brillo = 1.1, rango = 11 }, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta8", clase = "WedgePart", tamano = {1.5235224906412206, 1.971617340829815, 1.5235224906412206}, posicion = {259.26051662694556, 7.269906779019309, -14.737641335634667}, color = {176, 96, 255}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "GemaCueva4", clase = "WedgePart", tamano = {2.0767834361889763, 3.1151751542834645, 2.0767834361889763}, posicion = {252.79695720989298, 9.6, -10.353311808051469}, color = {176, 96, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta9", clase = "WedgePart", tamano = {1.4710549339671914, 1.9037181498398952, 1.4710549339671914}, posicion = {252.79695720989298, 7.350151277461942, -10.353311808051469}, color = {176, 96, 255}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "GemaCueva5", clase = "WedgePart", tamano = {2.23024973146435, 3.345374597196525, 2.23024973146435}, posicion = {253.7793032053752, 9.6, -11.292618223557405}, color = {176, 96, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = { color = {176, 96, 255}, brillo = 1.1, rango = 11 }, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta10", clase = "WedgePart", tamano = {1.5797602264539146, 2.0443955871756545, 1.5797602264539146}, posicion = {253.7793032053752, 7.183896124246953, -11.292618223557405}, color = {176, 96, 255}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "GemaCueva6", clase = "WedgePart", tamano = {2.054710311192811, 3.0820654667892167, 2.054710311192811}, posicion = {265.82539445356457, 9.6, -14.49257091841747}, color = {176, 96, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta11", clase = "WedgePart", tamano = {1.4554198037615744, 1.8834844519267437, 1.4554198037615744}, posicion = {265.82539445356457, 7.374063829541121, -14.49257091841747}, color = {176, 96, 255}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "GemaCueva7", clase = "WedgePart", tamano = {2.6006612893021663, 3.9009919339532493, 2.6006612893021663}, posicion = {257.38141117302087, 9.6, -8.196692443653106}, color = {176, 96, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = { color = {176, 96, 255}, brillo = 1.1, rango = 11 }, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta12", clase = "WedgePart", tamano = {1.8421350799223677, 2.3839395151936524, 1.8421350799223677}, posicion = {257.38141117302087, 6.782616936589319, -8.196692443653106}, color = {176, 96, 255}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca71", clase = "Part", tamano = {3.3056094568163066, 2.7708533036536576, 3.3056094568163066}, posicion = {264.86173753239166, 8.2, -10.999291141500041}, color = {84, 78, 108}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca72", clase = "Part", tamano = {4.194169239445954, 3.509633243233844, 4.194169239445954}, posicion = {246.78663650485134, 8.2, 13.781328705826017}, color = {84, 78, 108}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca73", clase = "Part", tamano = {2.6765373560756727, 1.9264700566667143, 2.6765373560756727}, posicion = {266.7638617122253, 8.2, 13.575816491917248}, color = {84, 78, 108}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca74", clase = "Part", tamano = {2.900521981892876, 2.7643889971881705, 2.900521981892876}, posicion = {252.41569342109005, 8.2, 10.61052647197017}, color = {84, 78, 108}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca75", clase = "Part", tamano = {3.6232724710469286, 3.3485415969875536, 3.6232724710469286}, posicion = {263.56823605861047, 8.2, -15.160131508868545}, color = {84, 78, 108}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca76", clase = "Part", tamano = {2.211081539207032, 1.8712288668393877, 2.211081539207032}, posicion = {263.024832109814, 8.2, 10.501146326815412}, color = {84, 78, 108}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca77", clase = "Part", tamano = {2.319922202402384, 2.031261471722968, 2.319922202402384}, posicion = {249.60367088224493, 8.2, 10.030899483613606}, color = {84, 78, 108}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca78", clase = "Part", tamano = {2.5099280377012945, 1.7968410903448988, 2.5099280377012945}, posicion = {259.97054304916287, 8.2, 14.653954269248}, color = {84, 78, 108}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "NieblaCueva", clase = "Part", tamano = {16, 3, 10}, posicion = {253, 9.2, -11}, color = {190, 170, 235}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.8, luz = nil, fx = "niebla" },
	{ carpeta = "Decoracion", nombre = "AntorchaPoste11", clase = "Part", tamano = {0.7, 4.6, 0.7}, posicion = {240, 9.3, -5}, color = {96, 64, 38}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaCopa11", clase = "Part", tamano = {1.5, 0.8, 1.5}, posicion = {240, 11.8, -5}, color = {70, 70, 80}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlama11", clase = "Part", tamano = {1.5, 2.0, 1.5}, posicion = {240, 12.8, -5}, color = {255, 176, 66}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = { color = {255, 170, 80}, brillo = 1.6, rango = 15 }, fx = "fuego" },
	{ carpeta = "Decoracion", nombre = "AntorchaPoste12", clase = "Part", tamano = {0.7, 4.6, 0.7}, posicion = {266, 9.3, 5}, color = {96, 64, 38}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaCopa12", clase = "Part", tamano = {1.5, 0.8, 1.5}, posicion = {266, 11.8, 5}, color = {70, 70, 80}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlama12", clase = "Part", tamano = {1.5, 2.0, 1.5}, posicion = {266, 12.8, 5}, color = {255, 176, 66}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = { color = {255, 170, 80}, brillo = 1.6, rango = 15 }, fx = "fuego" },
	{ carpeta = "Plataformas", nombre = "IslaSuperficie6", clase = "Part", tamano = {2.4, 38, 38}, posicion = {317, 7.8, 0}, color = {140, 222, 168}, material = "Grass", colision = true, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaBorde6", clase = "Part", tamano = {2.0, 41.4, 41.4}, posicion = {317, 6.4, 0}, color = {246, 250, 255}, material = "Snow", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono26", clase = "Part", tamano = {3.2, 32.93333333333334, 32.93333333333334}, posicion = {317.265777303762, 4.0, -0.26023639909699847}, color = {168, 182, 205}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono27", clase = "Part", tamano = {3.2, 27.866666666666667, 27.866666666666667}, posicion = {317.96302578477247, 0.8999999999999999, 0.28861937867418597}, color = {154, 168, 191}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono28", clase = "Part", tamano = {3.2, 22.8, 22.8}, posicion = {316.1746602970264, -2.2, -0.13733590156267117}, color = {168, 182, 205}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono29", clase = "Part", tamano = {3.2, 17.733333333333334, 17.733333333333334}, posicion = {316.1823693335186, -5.300000000000001, -0.03607620134676348}, color = {154, 168, 191}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono30", clase = "Part", tamano = {3.2, 12.666666666666668, 12.666666666666668}, posicion = {317.40139533209003, -8.4, 0.5761743377586246}, color = {168, 182, 205}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono31", clase = "Part", tamano = {3.2, 7.599999999999998, 7.599999999999998}, posicion = {317.53297268968197, -11.5, -0.20138767179835582}, color = {154, 168, 191}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca79", clase = "Part", tamano = {3.243215623815852, 3.159632337292777, 3.243215623815852}, posicion = {333.44470266475, 7.076197651857509, 10.664509096435902}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca80", clase = "Part", tamano = {4.269081189760868, 3.6633276672847845, 4.269081189760868}, posicion = {323.5451883552286, 6.755741978812889, 18.47486155278517}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca81", clase = "Part", tamano = {3.504094078889846, 3.055300783707282, 3.504094078889846}, posicion = {308.99248018800057, 6.640152821772512, 17.889651378951935}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca82", clase = "Part", tamano = {3.9853676008619825, 3.2416839857003876, 3.9853676008619825}, posicion = {300.66912898199683, 7.480520192558258, 10.838018813110805}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca83", clase = "Part", tamano = {4.292314867375809, 3.6857379453486225, 4.292314867375809}, posicion = {300.51832956562504, 6.945160682447465, -10.607287103338445}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca84", clase = "Part", tamano = {3.8403706820201395, 3.4613767519927334, 3.8403706820201395}, posicion = {311.70317639898263, 6.939884994928264, -18.870709041784984}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca85", clase = "Part", tamano = {4.272118326462668, 3.763775765269404, 4.272118326462668}, posicion = {321.6291887868819, 6.557943872726867, -19.045487947947326}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca86", clase = "Part", tamano = {3.4470865864673246, 3.437437682339616, 3.4470865864673246}, posicion = {333.66100181923383, 6.991620262656489, -10.323323998571762}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Cielo", clase = "Part", tamano = {34, 2, 34}, posicion = {317, 8, 0}, color = {140, 222, 168}, material = "Grass", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Nube", clase = "Part", tamano = {11.327553080694184, 3.6, 9.295272723505422}, posicion = {334.8432975077598, 9.405064675665885, -22.1975024458753}, color = {255, 255, 255}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.32, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Nube2", clase = "Part", tamano = {12.75094860672057, 3.6, 8.5657698700632}, posicion = {317.8399155960467, 6.931717866802605, 19.76032801919215}, color = {255, 255, 255}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.32, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Nube3", clase = "Part", tamano = {9.019975975557381, 3.6, 9.979932799832707}, posicion = {334.9845923694477, 7.559588095419244, 17.92581231547951}, color = {255, 255, 255}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.32, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Nube4", clase = "Part", tamano = {10.187215305994, 3.6, 8.413808477566073}, posicion = {339.7767409791187, 8.676532690950369, 17.93297418637335}, color = {255, 255, 255}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.32, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Nube5", clase = "Part", tamano = {11.8129229419074, 3.6, 8.389581128026876}, posicion = {318.6956259314514, 11.389017693616246, -19.193757786704452}, color = {255, 255, 255}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.32, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Nube6", clase = "Part", tamano = {10.71037827371899, 3.6, 8.927179198991068}, posicion = {334.6661966526315, 6.851479827304231, 20.803732184348007}, color = {255, 255, 255}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.32, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Nube7", clase = "Part", tamano = {10.025775065300335, 3.6, 8.377683386440134}, posicion = {320.5524902111701, 6.931399361401942, -28.828179501245938}, color = {255, 255, 255}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.32, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Nube8", clase = "Part", tamano = {12.947422029278131, 3.6, 7.9700668264506636}, posicion = {310.41589824326326, 9.124387406655527, 18.711586796675732}, color = {255, 255, 255}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.32, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Nube9", clase = "Part", tamano = {11.55485429916532, 3.6, 9.139101737050499}, posicion = {325.50584903323164, 7.841211789170605, -16.553257089810913}, color = {255, 255, 255}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.32, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Nube10", clase = "Part", tamano = {14.810770530758647, 3.6, 8.795684303019502}, posicion = {304.09507175497856, 10.511952074252404, 23.180754765523012}, color = {255, 255, 255}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.32, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Nube11", clase = "Part", tamano = {12.19120863860287, 3.6, 7.533306451786904}, posicion = {326.4026830684388, 10.373895033559489, 17.379384764877898}, color = {255, 255, 255}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.32, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Nube12", clase = "Part", tamano = {9.5, 3.4, 7.5}, posicion = {306, 10.2, 13}, color = {255, 255, 255}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.28, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Nube13", clase = "Part", tamano = {9.5, 3.4, 7.5}, posicion = {328, 10.2, -13}, color = {255, 255, 255}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.28, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Nube14", clase = "Part", tamano = {9.5, 3.4, 7.5}, posicion = {330, 10.2, 12}, color = {255, 255, 255}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.28, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Nube15", clase = "Part", tamano = {9.5, 3.4, 7.5}, posicion = {304, 10.2, -13}, color = {255, 255, 255}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.28, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "ArcoCielo", clase = "Part", tamano = {1.6, 11, 1.6}, posicion = {309.5, 14.5, -13}, color = {245, 240, 252}, material = "Marble", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "ArcoCielo2", clase = "Part", tamano = {1.6, 11, 1.6}, posicion = {324.5, 14.5, -13}, color = {245, 240, 252}, material = "Marble", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "ArcoCieloViga", clase = "Part", tamano = {17.5, 1.4, 2.2}, posicion = {317, 20.4, -13}, color = {245, 240, 252}, material = "Marble", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "GemaCielo", clase = "WedgePart", tamano = {2.76, 4.14, 2.76}, posicion = {317, 23.2, -13}, color = {255, 120, 200}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta13", clase = "WedgePart", tamano = {1.9549999999999998, 2.53, 1.9549999999999998}, posicion = {317, 20.21, -13}, color = {255, 120, 200}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "GemaCielo2", clase = "WedgePart", tamano = {1.92, 2.8800000000000003, 1.92}, posicion = {306, 11.4, -7}, color = {255, 140, 215}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta14", clase = "WedgePart", tamano = {1.36, 1.7600000000000002, 1.36}, posicion = {306, 9.32, -7}, color = {255, 140, 215}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "GemaCielo3", clase = "WedgePart", tamano = {1.92, 2.8800000000000003, 1.92}, posicion = {328, 11.4, 7}, color = {255, 140, 215}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta15", clase = "WedgePart", tamano = {1.36, 1.7600000000000002, 1.36}, posicion = {328, 9.32, 7}, color = {255, 140, 215}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tronco10", clase = "Part", tamano = {1.4400000000000002, 5.2, 1.4400000000000002}, posicion = {307, 11.56, 12.5}, color = {110, 76, 46}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Rama10", clase = "Part", tamano = {0.8, 2.72, 0.8}, posicion = {307.88, 13.96, 12.5}, color = {110, 76, 46}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, -38}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa28", clase = "Part", tamano = {5.920000000000001, 5.120000000000001, 5.920000000000001}, posicion = {307, 16.36, 12.5}, color = {39, 174, 96}, material = "LeafyGrass", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa29", clase = "Part", tamano = {3.84, 3.3600000000000003, 3.84}, posicion = {309.08, 15.08, 13.62}, color = {34, 160, 84}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa30", clase = "Part", tamano = {3.3600000000000003, 3.04, 3.3600000000000003}, posicion = {305.08, 15.4, 11.219999999999999}, color = {52, 188, 104}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tronco11", clase = "Part", tamano = {1.26, 4.55, 1.26}, posicion = {327, 11.24, -12.5}, color = {110, 76, 46}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Rama11", clase = "Part", tamano = {0.8, 2.38, 0.8}, posicion = {327.77, 13.34, -12.5}, color = {110, 76, 46}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, -38}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa31", clase = "Part", tamano = {5.18, 4.4799999999999995, 5.18}, posicion = {327, 15.44, -12.5}, color = {28, 146, 76}, material = "LeafyGrass", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa32", clase = "Part", tamano = {3.36, 2.94, 3.36}, posicion = {328.82, 14.32, -11.52}, color = {39, 174, 96}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa33", clase = "Part", tamano = {2.94, 2.6599999999999997, 2.94}, posicion = {325.32, 14.6, -13.62}, color = {34, 160, 84}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo33", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {307.9054453036819, 9.65, -14.706772649320287}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor33", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {307.9054453036819, 10.45, -14.706772649320287}, color = {255, 150, 210}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo34", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {306.6135610801981, 9.65, 12.151206473187353}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor34", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {306.6135610801981, 10.45, 12.151206473187353}, color = {190, 170, 255}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo35", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {311.8888199201955, 9.65, 14.025189088700294}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor35", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {311.8888199201955, 10.45, 14.025189088700294}, color = {255, 150, 210}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo36", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {309.3568410371639, 9.65, 10.661011113530554}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor36", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {309.3568410371639, 10.45, 10.661011113530554}, color = {255, 255, 255}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo37", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {330.4359634082807, 9.65, 14.447093601061678}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor37", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {330.4359634082807, 10.45, 14.447093601061678}, color = {255, 150, 210}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo38", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {320.8235336166829, 9.65, 9.419814465669676}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor38", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {320.8235336166829, 10.45, 9.419814465669676}, color = {255, 255, 255}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo39", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {327.1553797012939, 9.65, 7.779431583158448}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor39", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {327.1553797012939, 10.45, 7.779431583158448}, color = {255, 150, 210}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo40", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {307.7723320983973, 9.65, 12.911507800778823}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor40", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {307.7723320983973, 10.45, 12.911507800778823}, color = {255, 150, 210}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo41", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {304.2223235067899, 9.65, -10.777764020893386}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor41", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {304.2223235067899, 10.45, -10.777764020893386}, color = {255, 255, 255}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tallo42", clase = "Part", tamano = {0.28, 1.3, 0.28}, posicion = {327.4451219772271, 9.65, -12.142734865113312}, color = {46, 160, 80}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Flor42", clase = "Part", tamano = {0.95, 0.7, 0.95}, posicion = {327.4451219772271, 10.45, -12.142734865113312}, color = {255, 150, 210}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaPoste13", clase = "Part", tamano = {0.7, 4.6, 0.7}, posicion = {304, 11.3, -5}, color = {96, 64, 38}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaCopa13", clase = "Part", tamano = {1.5, 0.8, 1.5}, posicion = {304, 13.8, -5}, color = {70, 70, 80}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlama13", clase = "Part", tamano = {1.5, 2.0, 1.5}, posicion = {304, 14.8, -5}, color = {255, 176, 66}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = { color = {255, 170, 80}, brillo = 1.6, rango = 15 }, fx = "fuego" },
	{ carpeta = "Decoracion", nombre = "AntorchaPoste14", clase = "Part", tamano = {0.7, 4.6, 0.7}, posicion = {330, 11.3, 5}, color = {96, 64, 38}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaCopa14", clase = "Part", tamano = {1.5, 0.8, 1.5}, posicion = {330, 13.8, 5}, color = {70, 70, 80}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlama14", clase = "Part", tamano = {1.5, 2.0, 1.5}, posicion = {330, 14.8, 5}, color = {255, 176, 66}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = { color = {255, 170, 80}, brillo = 1.6, rango = 15 }, fx = "fuego" },
	{ carpeta = "Plataformas", nombre = "IslaSuperficie7", clase = "Part", tamano = {2.4, 30, 30}, posicion = {63, -0.19999999999999996, 58}, color = {246, 226, 172}, material = "Sand", colision = true, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaBorde7", clase = "Part", tamano = {2.0, 33.4, 33.4}, posicion = {63, -1.6, 58}, color = {238, 214, 154}, material = "Sand", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono32", clase = "Part", tamano = {3.2, 25.384615384615383, 25.384615384615383}, posicion = {62.15059407196418, -4.0, 58.87495927295488}, color = {96, 90, 104}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono33", clase = "Part", tamano = {3.2, 20.76923076923077, 20.76923076923077}, posicion = {63.224685627745764, -7.1, 58.50475654694474}, color = {82, 76, 90}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono34", clase = "Part", tamano = {3.2, 16.153846153846153, 16.153846153846153}, posicion = {63.09375674878074, -10.2, 57.09776791679307}, color = {96, 90, 104}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono35", clase = "Part", tamano = {3.2, 11.538461538461537, 11.538461538461537}, posicion = {62.98561446529119, -13.3, 58.19863226345872}, color = {82, 76, 90}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono36", clase = "Part", tamano = {3.2, 6.923076923076922, 6.923076923076922}, posicion = {62.4835911824481, -16.4, 57.931849314675276}, color = {96, 90, 104}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca87", clase = "Part", tamano = {4.404880635977524, 3.72553667675612, 4.404880635977524}, posicion = {78.55641694638182, -1.4612006223875782, 56.83471385903519}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca88", clase = "Part", tamano = {4.155834340346926, 4.126814838337747, 4.155834340346926}, posicion = {74.8851952058773, -0.8337253558545008, 68.10456010513033}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca89", clase = "Part", tamano = {4.242637700859527, 3.085265585342854, 4.242637700859527}, posicion = {69.59849015475717, -1.189100831992203, 72.13576767202873}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca90", clase = "Part", tamano = {3.35655084260193, 2.723883122737119, 3.35655084260193}, posicion = {58.87721573154642, -0.7454822509572321, 73.0453530990732}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca91", clase = "Part", tamano = {3.945061130267458, 3.169463807285889, 3.945061130267458}, posicion = {50.586475799801896, -0.22150862513617064, 67.44798480794164}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca92", clase = "Part", tamano = {3.540350601222805, 2.52754549261448, 3.540350601222805}, posicion = {47.47380272625827, -1.522795376028455, 56.4843489132208}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca93", clase = "Part", tamano = {4.257513072550769, 4.080740701689981, 4.257513072550769}, posicion = {50.66586364547035, -0.4316922351995014, 48.44860845803764}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca94", clase = "Part", tamano = {4.01596968914592, 3.7669603867277894, 4.01596968914592}, posicion = {56.587286104439194, -0.24620919863152468, 43.77899087639413}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca95", clase = "Part", tamano = {3.564326287013554, 3.4239735203437727, 3.564326287013554}, posicion = {66.76952475699895, -0.6625276471729984, 42.862276158339654}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca96", clase = "Part", tamano = {4.335245831349319, 3.2265774324521375, 4.335245831349319}, posicion = {76.27050441330383, -0.7397206425500911, 49.7991639074736}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Espuma6", clase = "Part", tamano = {0.5, 37, 37}, posicion = {63, -4.55, 58}, color = {240, 250, 255}, material = "SmoothPlastic", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0.45, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {63, 0.72, 16.0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral2", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {63, 0.72, 18.416666666666668}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral3", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {63, 0.72, 20.833333333333332}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral4", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {63, 0.72, 23.25}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral5", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {63, 0.72, 25.666666666666664}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral6", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {63, 0.72, 28.083333333333336}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral7", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {63, 0.72, 30.5}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral8", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {63, 0.72, 32.91666666666667}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral9", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {63, 0.72, 35.33333333333333}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral10", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {63, 0.72, 37.75}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral11", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {63, 0.72, 40.16666666666667}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral12", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {63, 0.72, 42.58333333333333}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral13", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {63, 0.72, 45.0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda21", clase = "Part", tamano = {0.22, 0.22, 29.0}, posicion = {58.55, 3.5, 30.5}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {90.0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda22", clase = "Part", tamano = {0.22, 0.22, 29.0}, posicion = {58.55, 2.45, 30.5}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {90.0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente43", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {58.55, 2.45, 16.0}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente44", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {58.55, 2.45, 23.25}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente45", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {58.55, 2.45, 30.5}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente46", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {58.55, 2.45, 37.75}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente47", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {58.55, 2.45, 45.0}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda23", clase = "Part", tamano = {0.22, 0.22, 29.0}, posicion = {67.45, 3.5, 30.5}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {90.0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda24", clase = "Part", tamano = {0.22, 0.22, 29.0}, posicion = {67.45, 2.45, 30.5}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {90.0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente48", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {67.45, 2.45, 16.0}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente49", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {67.45, 2.45, 23.25}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente50", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {67.45, 2.45, 30.5}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente51", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {67.45, 2.45, 37.75}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente52", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {67.45, 2.45, 45.0}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaPoste13", clase = "Part", tamano = {0.6, 6.4, 0.6}, posicion = {58.55, 4.2, 20}, color = {52, 56, 68}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaGlobo13", clase = "Part", tamano = {1.7, 1.7, 1.7}, posicion = {58.55, 7.9, 20}, color = {255, 226, 160}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.25, luz = { color = {255, 214, 150}, brillo = 1.5, rango = 16 }, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaTecho13", clase = "WedgePart", tamano = {2.4, 0.5, 2.4}, posicion = {58.55, 8.9, 20}, color = {52, 56, 68}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaPoste14", clase = "Part", tamano = {0.6, 6.4, 0.6}, posicion = {67.45, 4.2, 41}, color = {52, 56, 68}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaGlobo14", clase = "Part", tamano = {1.7, 1.7, 1.7}, posicion = {67.45, 7.9, 41}, color = {255, 226, 160}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.25, luz = { color = {255, 214, 150}, brillo = 1.5, rango = 16 }, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaTecho14", clase = "WedgePart", tamano = {2.4, 0.5, 2.4}, posicion = {67.45, 8.9, 41}, color = {52, 56, 68}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Muelle", clase = "Part", tamano = {8.6, 0.55, 2.3}, posicion = {63, 0.75, 66.0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Muelle2", clase = "Part", tamano = {8.6, 0.55, 2.3}, posicion = {63, 0.75, 68.45}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Muelle3", clase = "Part", tamano = {8.6, 0.55, 2.3}, posicion = {63, 0.75, 70.9}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Muelle4", clase = "Part", tamano = {8.6, 0.55, 2.3}, posicion = {63, 0.75, 73.35}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Muelle5", clase = "Part", tamano = {8.6, 0.55, 2.3}, posicion = {63, 0.75, 75.8}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Muelle6", clase = "Part", tamano = {8.6, 0.55, 2.3}, posicion = {63, 0.75, 78.25}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Muelle7", clase = "Part", tamano = {8.6, 0.55, 2.3}, posicion = {63, 0.75, 80.7}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Pilote", clase = "Part", tamano = {0.8, 6.5, 0.8}, posicion = {59.4, -1.6, 68}, color = {110, 78, 48}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Pilote2", clase = "Part", tamano = {0.8, 6.5, 0.8}, posicion = {59.4, -1.6, 74}, color = {110, 78, 48}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Pilote3", clase = "Part", tamano = {0.8, 6.5, 0.8}, posicion = {59.4, -1.6, 80}, color = {110, 78, 48}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Pilote4", clase = "Part", tamano = {0.8, 6.5, 0.8}, posicion = {66.6, -1.6, 68}, color = {110, 78, 48}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Pilote5", clase = "Part", tamano = {0.8, 6.5, 0.8}, posicion = {66.6, -1.6, 74}, color = {110, 78, 48}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Pilote6", clase = "Part", tamano = {0.8, 6.5, 0.8}, posicion = {66.6, -1.6, 80}, color = {110, 78, 48}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "PadPesca", clase = "Part", tamano = {7, 0.8, 7}, posicion = {63, 1.45, 79}, color = {60, 190, 235}, material = "Neon", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Caja", clase = "Part", tamano = {2.6, 2.6, 2.6}, posicion = {54, 2.3, 52}, color = {170, 128, 80}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Barril", clase = "Part", tamano = {2.2, 3.0, 2.2}, posicion = {57.2, 2.5, 52}, color = {140, 96, 58}, material = "Wood", colision = true, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Caja2", clase = "Part", tamano = {2.6, 2.6, 2.6}, posicion = {72, 2.3, 52}, color = {170, 128, 80}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 17, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Barril2", clase = "Part", tamano = {2.2, 3.0, 2.2}, posicion = {75.2, 2.5, 52}, color = {140, 96, 58}, material = "Wood", colision = true, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Caja3", clase = "Part", tamano = {2.6, 2.6, 2.6}, posicion = {55, 2.3, 63}, color = {170, 128, 80}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 34, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Barril3", clase = "Part", tamano = {2.2, 3.0, 2.2}, posicion = {58.2, 2.5, 63}, color = {140, 96, 58}, material = "Wood", colision = true, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Caja4", clase = "Part", tamano = {2.6, 2.6, 2.6}, posicion = {71, 2.3, 64}, color = {170, 128, 80}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 51, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Barril4", clase = "Part", tamano = {2.2, 3.0, 2.2}, posicion = {74.2, 2.5, 64}, color = {140, 96, 58}, material = "Wood", colision = true, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "BarcoCasco", clase = "WedgePart", tamano = {5.5, 3.2, 15}, posicion = {72.5, -2.6, 76}, color = {146, 84, 52}, material = "WoodPlanks", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "BarcoCubierta", clase = "Part", tamano = {5.2, 0.5, 13.5}, posicion = {72.5, -0.8, 76}, color = {196, 152, 102}, material = "WoodPlanks", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "BarcoMastil", clase = "Part", tamano = {0.55, 13, 0.55}, posicion = {72.5, 5.6, 76}, color = {110, 78, 48}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "BarcoVela", clase = "WedgePart", tamano = {0.3, 8.5, 6.5}, posicion = {72.5, 6.4, 79.2}, color = {252, 250, 246}, material = "Fabric", colision = false, forma = nil, rotacion = {0, 90, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco21", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {53, 2.2, 50}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 6}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco22", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {53.3325, 4.3374999999999995, 50}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 11}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco23", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {53.817, 6.475, 50}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 16}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco24", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {54.4535, 8.612499999999999, 50}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 21}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco25", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {55.242, 10.749999999999998, 50}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 26}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cocos5", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {56.1825, 12.287499999999998, 50}, color = {96, 72, 40}, material = "Wood", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja33", clase = "Part", tamano = {7.22, 0.35, 2.0}, posicion = {59.412499999999994, 13.187499999999998, 50.0}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, 0, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja34", clase = "Part", tamano = {7.22, 0.35, 2.0}, posicion = {58.215204863090975, 12.87664161541721, 52.510181455506014}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -51, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja35", clase = "Part", tamano = {7.22, 0.35, 2.0}, posicion = {55.510945238658636, 12.796240959706475, 53.15941675037019}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -102, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja36", clase = "Part", tamano = {7.22, 0.35, 2.0}, posicion = {53.30454892687157, 13.00590380010418, 51.46638931415874}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -153, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja37", clase = "Part", tamano = {7.22, 0.35, 2.0}, posicion = {53.231748171814395, 13.024805342769678, 48.686240642865165}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -204, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja38", clase = "Part", tamano = {7.22, 0.35, 2.0}, posicion = {55.34651448431885, 12.801129669484371, 46.88005958108631}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -255, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja39", clase = "Part", tamano = {7.22, 0.35, 2.0}, posicion = {58.08104636490469, 12.863893202250019, 47.38687510816892}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -306, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja40", clase = "Part", tamano = {7.22, 0.35, 2.0}, posicion = {59.40807339725727, 13.16656561750282, 49.83095486133529}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -357, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco26", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {73, 2.2, 66}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, -6}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco27", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {72.7025, 4.1125, 66}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, -11}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco28", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {72.269, 6.0249999999999995, 66}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, -16}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco29", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {71.6995, 7.937499999999999, 66}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, -21}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco30", clase = "Part", tamano = {1.5, 2.6, 1.5}, posicion = {70.994, 9.849999999999998, 66}, color = {168, 128, 84}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, -26}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cocos6", clase = "Part", tamano = {1.6, 1.6, 1.6}, posicion = {70.1525, 11.162499999999998, 66}, color = {96, 72, 40}, material = "Wood", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja41", clase = "Part", tamano = {6.46, 0.35, 2.0}, posicion = {73.0425, 12.062499999999998, 66.0}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, 0, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja42", clase = "Part", tamano = {6.46, 0.35, 2.0}, posicion = {71.97123593013403, 11.75164161541721, 68.24595182861064}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -51, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja43", clase = "Part", tamano = {6.46, 0.35, 2.0}, posicion = {69.55163521353668, 11.671240959706475, 68.8268465661207}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -102, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja44", clase = "Part", tamano = {6.46, 0.35, 2.0}, posicion = {67.57749114509562, 11.88090380010418, 67.31203254424729}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -153, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja45", clase = "Part", tamano = {6.46, 0.35, 2.0}, posicion = {67.51235362741289, 11.899805342769678, 64.82453110151094}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -204, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja46", clase = "Part", tamano = {6.46, 0.35, 2.0}, posicion = {69.40451295965372, 11.676129669484371, 63.208474362024596}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -255, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja47", clase = "Part", tamano = {6.46, 0.35, 2.0}, posicion = {71.85119937912525, 11.738893202250019, 63.6619408862564}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -306, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHoja48", clase = "Part", tamano = {6.46, 0.35, 2.0}, posicion = {73.03853935544072, 12.04156561750282, 65.84874908645789}, color = {58, 196, 108}, material = "LeafyGrass", colision = false, forma = nil, rotacion = {0, -357, -24}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaPoste15", clase = "Part", tamano = {0.6, 6.4, 0.6}, posicion = {58, 4.2, 58}, color = {52, 56, 68}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaGlobo15", clase = "Part", tamano = {1.7, 1.7, 1.7}, posicion = {58, 7.9, 58}, color = {255, 226, 160}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.25, luz = { color = {255, 214, 150}, brillo = 1.5, rango = 16 }, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaTecho15", clase = "WedgePart", tamano = {2.4, 0.5, 2.4}, posicion = {58, 8.9, 58}, color = {52, 56, 68}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaPoste16", clase = "Part", tamano = {0.6, 6.4, 0.6}, posicion = {68, 4.2, 58}, color = {52, 56, 68}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaGlobo16", clase = "Part", tamano = {1.7, 1.7, 1.7}, posicion = {68, 7.9, 58}, color = {255, 226, 160}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.25, luz = { color = {255, 214, 150}, brillo = 1.5, rango = 16 }, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaTecho16", clase = "WedgePart", tamano = {2.4, 0.5, 2.4}, posicion = {68, 8.9, 58}, color = {52, 56, 68}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Cofre", clase = "Part", tamano = {3.2, 2.0, 2.4}, posicion = {52, 2.0, 66}, color = {128, 84, 44}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 25, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "CofreTapa", clase = "Part", tamano = {3.4, 0.9, 2.6}, posicion = {52, 3.35, 66}, color = {104, 66, 34}, material = "Wood", colision = false, forma = nil, rotacion = {0, 25, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "GemaCofre", clase = "WedgePart", tamano = {1.2, 1.8, 1.2}, posicion = {52, 4.6, 66}, color = {255, 214, 80}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta16", clase = "WedgePart", tamano = {0.85, 1.1, 0.85}, posicion = {52, 3.3, 66}, color = {255, 214, 80}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "IslaSuperficie8", clase = "Part", tamano = {2.4, 34, 34}, posicion = {125, 1.8, -62}, color = {96, 210, 130}, material = "Grass", colision = true, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaBorde8", clase = "Part", tamano = {2.0, 37.4, 37.4}, posicion = {125, 0.3999999999999999, -62}, color = {238, 220, 168}, material = "Sand", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono37", clase = "Part", tamano = {3.2, 28.76923076923077, 28.76923076923077}, posicion = {125.4281693921161, -2.0, -62.80680329122238}, color = {92, 98, 88}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono38", clase = "Part", tamano = {3.2, 23.538461538461537, 23.538461538461537}, posicion = {125.87873545956343, -5.1, -61.011411463912545}, color = {78, 84, 74}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono39", clase = "Part", tamano = {3.2, 18.307692307692307, 18.307692307692307}, posicion = {125.45977945668197, -8.2, -62.662690022977074}, color = {92, 98, 88}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono40", clase = "Part", tamano = {3.2, 13.076923076923077, 13.076923076923077}, posicion = {124.53470922411135, -11.3, -62.675104894004846}, color = {78, 84, 74}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono41", clase = "Part", tamano = {3.2, 7.846153846153845, 7.846153846153845}, posicion = {124.7643478495357, -14.4, -61.45617300101159}, color = {92, 98, 88}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca97", clase = "Part", tamano = {3.785614849483144, 2.698346160832572, 3.785614849483144}, posicion = {142.59639408053226, 1.6865328820895742, -61.64374817529075}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca98", clase = "Part", tamano = {3.442856676300202, 2.566369893489432, 3.442856676300202}, posicion = {139.0901532810057, 1.2990760139506556, -51.45355128406893}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca99", clase = "Part", tamano = {4.1878033964724715, 3.0906773221405284, 4.1878033964724715}, posicion = {128.43070175162777, 1.4065035985396004, -44.737604873848525}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca100", clase = "Part", tamano = {3.184752132626781, 2.5228660688650537, 3.184752132626781}, posicion = {121.53591719025627, 0.8522825417523876, -44.74427253671298}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca101", clase = "Part", tamano = {4.4540292426681365, 3.8310822891430414, 4.4540292426681365}, posicion = {110.03434498793035, 0.9640850460825621, -52.73775566832128}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca102", clase = "Part", tamano = {3.5127849557881548, 2.8130992137637585, 3.5127849557881548}, posicion = {107.40139484711801, 1.4413382160177193, -62.22157769056407}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca103", clase = "Part", tamano = {3.3924529932280016, 3.3493974739795096, 3.3924529932280016}, posicion = {109.98054957351914, 0.410225677287559, -71.1747538869707}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca104", clase = "Part", tamano = {2.9681779030129203, 2.2163625405802767, 2.9681779030129203}, posicion = {121.05683355221362, 1.2633829393496037, -79.15259275926097}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca105", clase = "Part", tamano = {3.826851194871086, 2.9655737487574494, 3.826851194871086}, posicion = {132.4228196414189, 1.1098701970573788, -77.95812484507394}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca106", clase = "Part", tamano = {3.2185896668796663, 3.1725160221980375, 3.2185896668796663}, posicion = {138.05074341354404, 1.6301116616272562, -73.80839092992086}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Espuma7", clase = "Part", tamano = {0.5, 41, 41}, posicion = {125, -4.55, -62}, color = {240, 250, 255}, material = "SmoothPlastic", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0.45, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral14", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {125, 2.7199999999999998, -18.0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral15", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {125, 2.7199999999999998, -20.416666666666668}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral16", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {125, 2.7199999999999998, -22.833333333333332}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral17", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {125, 2.7199999999999998, -25.25}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral18", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {125, 2.7199999999999998, -27.666666666666664}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral19", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {125, 2.7199999999999998, -30.083333333333336}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral20", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {125, 2.7199999999999998, -32.5}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral21", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {125, 2.7199999999999998, -34.91666666666667}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral22", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {125, 2.7199999999999998, -37.33333333333333}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral23", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {125, 2.7199999999999998, -39.75}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral24", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {125, 2.7199999999999998, -42.16666666666667}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral25", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {125, 2.7199999999999998, -44.58333333333333}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral26", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {125, 2.7199999999999998, -47.0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda25", clase = "Part", tamano = {0.22, 0.22, 29.0}, posicion = {120.55, 5.5, -32.5}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {90.0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda26", clase = "Part", tamano = {0.22, 0.22, 29.0}, posicion = {120.55, 4.45, -32.5}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {90.0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente53", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {120.55, 4.45, -18.0}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente54", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {120.55, 4.45, -25.25}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente55", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {120.55, 4.45, -32.5}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente56", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {120.55, 4.45, -39.75}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente57", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {120.55, 4.45, -47.0}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda27", clase = "Part", tamano = {0.22, 0.22, 29.0}, posicion = {129.45, 5.5, -32.5}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {90.0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda28", clase = "Part", tamano = {0.22, 0.22, 29.0}, posicion = {129.45, 4.45, -32.5}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {90.0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente58", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {129.45, 4.45, -18.0}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente59", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {129.45, 4.45, -25.25}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente60", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {129.45, 4.45, -32.5}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente61", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {129.45, 4.45, -39.75}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente62", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {129.45, 4.45, -47.0}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaPoste17", clase = "Part", tamano = {0.6, 6.4, 0.6}, posicion = {120.55, 6.2, -22}, color = {52, 56, 68}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaGlobo17", clase = "Part", tamano = {1.7, 1.7, 1.7}, posicion = {120.55, 9.9, -22}, color = {255, 226, 160}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.25, luz = { color = {255, 214, 150}, brillo = 1.5, rango = 16 }, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaTecho17", clase = "WedgePart", tamano = {2.4, 0.5, 2.4}, posicion = {120.55, 10.9, -22}, color = {52, 56, 68}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaPoste18", clase = "Part", tamano = {0.6, 6.4, 0.6}, posicion = {129.45, 6.2, -43}, color = {52, 56, 68}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaGlobo18", clase = "Part", tamano = {1.7, 1.7, 1.7}, posicion = {129.45, 9.9, -43}, color = {255, 226, 160}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.25, luz = { color = {255, 214, 150}, brillo = 1.5, rango = 16 }, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaTecho18", clase = "WedgePart", tamano = {2.4, 0.5, 2.4}, posicion = {129.45, 10.9, -43}, color = {52, 56, 68}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "PadCarrera", clase = "Part", tamano = {8, 0.8, 8}, posicion = {125, 3.45, -48}, color = {255, 210, 60}, material = "Neon", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0.12, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PistaCarrera", clase = "Part", tamano = {0.35, 27, 27}, posicion = {125, 3.18, -63}, color = {196, 190, 182}, material = "Pavement", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Anillo1", clase = "Part", tamano = {0.7, 9.5, 9.5}, posicion = {125, 8.5, -54}, color = {255, 110, 170}, material = "Glass", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0.72, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "AroAnillo", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 8.5, -48.9}, color = {255, 110, 170}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo2", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 11.049999999999999, -49.583270440699366}, color = {255, 110, 170}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 30}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo3", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 12.916729559300636, -51.45}, color = {255, 110, 170}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 60}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo4", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 13.6, -54.0}, color = {255, 110, 170}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo5", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 12.916729559300638, -56.55}, color = {255, 110, 170}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 120}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo6", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 11.049999999999999, -58.416729559300634}, color = {255, 110, 170}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 150}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo7", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 8.5, -59.1}, color = {255, 110, 170}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 180}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo8", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 5.949999999999999, -58.416729559300634}, color = {255, 110, 170}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 210}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo9", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 4.083270440699365, -56.550000000000004}, color = {255, 110, 170}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 240}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo10", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 3.4000000000000004, -54.0}, color = {255, 110, 170}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 270}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo11", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 4.083270440699364, -51.45}, color = {255, 110, 170}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 300}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo12", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 5.9499999999999975, -49.583270440699366}, color = {255, 110, 170}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 330}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Anillo2", clase = "Part", tamano = {0.7, 9.5, 9.5}, posicion = {136, 9.5, -60}, color = {255, 170, 60}, material = "Glass", colision = false, forma = "Cylinder", rotacion = {0, 45, 90}, transparencia = 0.72, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "AroAnillo13", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {139.60624458405138, 9.5, -56.393755415948604}, color = {255, 170, 60}, material = "Neon", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo14", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {139.12309942204854, 12.049999999999999, -56.876900577951446}, color = {255, 170, 60}, material = "Neon", colision = false, forma = nil, rotacion = {0, 45, 30}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo15", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {137.8031222920257, 13.916729559300636, -58.1968777079743}, color = {255, 170, 60}, material = "Neon", colision = false, forma = nil, rotacion = {0, 45, 60}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo16", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {136.0, 14.6, -60.0}, color = {255, 170, 60}, material = "Neon", colision = false, forma = nil, rotacion = {0, 45, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo17", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {134.1968777079743, 13.916729559300638, -61.8031222920257}, color = {255, 170, 60}, material = "Neon", colision = false, forma = nil, rotacion = {0, 45, 120}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo18", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {132.87690057795146, 12.049999999999999, -63.123099422048554}, color = {255, 170, 60}, material = "Neon", colision = false, forma = nil, rotacion = {0, 45, 150}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo19", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {132.39375541594862, 9.5, -63.606244584051396}, color = {255, 170, 60}, material = "Neon", colision = false, forma = nil, rotacion = {0, 45, 180}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo20", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {132.87690057795146, 6.949999999999999, -63.123099422048554}, color = {255, 170, 60}, material = "Neon", colision = false, forma = nil, rotacion = {0, 45, 210}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo21", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {134.1968777079743, 5.083270440699365, -61.8031222920257}, color = {255, 170, 60}, material = "Neon", colision = false, forma = nil, rotacion = {0, 45, 240}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo22", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {136.0, 4.4, -60.0}, color = {255, 170, 60}, material = "Neon", colision = false, forma = nil, rotacion = {0, 45, 270}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo23", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {137.8031222920257, 5.083270440699364, -58.1968777079743}, color = {255, 170, 60}, material = "Neon", colision = false, forma = nil, rotacion = {0, 45, 300}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo24", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {139.12309942204854, 6.9499999999999975, -56.876900577951446}, color = {255, 170, 60}, material = "Neon", colision = false, forma = nil, rotacion = {0, 45, 330}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Anillo3", clase = "Part", tamano = {0.7, 9.5, 9.5}, posicion = {137, 10.5, -71}, color = {120, 230, 120}, material = "Glass", colision = false, forma = "Cylinder", rotacion = {0, 90, 90}, transparencia = 0.72, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "AroAnillo25", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {142.1, 10.5, -71.0}, color = {120, 230, 120}, material = "Neon", colision = false, forma = nil, rotacion = {0, 90, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo26", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {141.41672955930065, 13.049999999999999, -71.0}, color = {120, 230, 120}, material = "Neon", colision = false, forma = nil, rotacion = {0, 90, 30}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo27", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {139.55, 14.916729559300636, -71.0}, color = {120, 230, 120}, material = "Neon", colision = false, forma = nil, rotacion = {0, 90, 60}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo28", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {137.0, 15.6, -71.0}, color = {120, 230, 120}, material = "Neon", colision = false, forma = nil, rotacion = {0, 90, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo29", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {134.45, 14.916729559300638, -71.0}, color = {120, 230, 120}, material = "Neon", colision = false, forma = nil, rotacion = {0, 90, 120}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo30", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {132.58327044069935, 13.049999999999999, -71.0}, color = {120, 230, 120}, material = "Neon", colision = false, forma = nil, rotacion = {0, 90, 150}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo31", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {131.9, 10.5, -71.0}, color = {120, 230, 120}, material = "Neon", colision = false, forma = nil, rotacion = {0, 90, 180}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo32", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {132.58327044069935, 7.949999999999999, -71.0}, color = {120, 230, 120}, material = "Neon", colision = false, forma = nil, rotacion = {0, 90, 210}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo33", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {134.45, 6.083270440699365, -71.0}, color = {120, 230, 120}, material = "Neon", colision = false, forma = nil, rotacion = {0, 90, 240}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo34", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {137.0, 5.4, -71.0}, color = {120, 230, 120}, material = "Neon", colision = false, forma = nil, rotacion = {0, 90, 270}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo35", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {139.55, 6.083270440699364, -71.0}, color = {120, 230, 120}, material = "Neon", colision = false, forma = nil, rotacion = {0, 90, 300}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo36", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {141.41672955930065, 7.9499999999999975, -71.0}, color = {120, 230, 120}, material = "Neon", colision = false, forma = nil, rotacion = {0, 90, 330}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Anillo4", clase = "Part", tamano = {0.7, 9.5, 9.5}, posicion = {126, 11.5, -77}, color = {80, 200, 255}, material = "Glass", colision = false, forma = "Cylinder", rotacion = {0, 135, 90}, transparencia = 0.72, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "AroAnillo37", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {129.60624458405138, 11.5, -80.6062445840514}, color = {80, 200, 255}, material = "Neon", colision = false, forma = nil, rotacion = {0, 135, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo38", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {129.12309942204854, 14.049999999999999, -80.12309942204855}, color = {80, 200, 255}, material = "Neon", colision = false, forma = nil, rotacion = {0, 135, 30}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo39", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {127.80312229202569, 15.916729559300636, -78.80312229202569}, color = {80, 200, 255}, material = "Neon", colision = false, forma = nil, rotacion = {0, 135, 60}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo40", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {126.0, 16.6, -77.0}, color = {80, 200, 255}, material = "Neon", colision = false, forma = nil, rotacion = {0, 135, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo41", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {124.19687770797431, 15.916729559300638, -75.19687770797431}, color = {80, 200, 255}, material = "Neon", colision = false, forma = nil, rotacion = {0, 135, 120}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo42", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {122.87690057795145, 14.049999999999999, -73.87690057795145}, color = {80, 200, 255}, material = "Neon", colision = false, forma = nil, rotacion = {0, 135, 150}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo43", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {122.3937554159486, 11.5, -73.3937554159486}, color = {80, 200, 255}, material = "Neon", colision = false, forma = nil, rotacion = {0, 135, 180}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo44", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {122.87690057795145, 8.95, -73.87690057795145}, color = {80, 200, 255}, material = "Neon", colision = false, forma = nil, rotacion = {0, 135, 210}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo45", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {124.1968777079743, 7.083270440699365, -75.19687770797431}, color = {80, 200, 255}, material = "Neon", colision = false, forma = nil, rotacion = {0, 135, 240}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo46", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {126.0, 6.4, -77.0}, color = {80, 200, 255}, material = "Neon", colision = false, forma = nil, rotacion = {0, 135, 270}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo47", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {127.80312229202569, 7.083270440699364, -78.80312229202569}, color = {80, 200, 255}, material = "Neon", colision = false, forma = nil, rotacion = {0, 135, 300}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo48", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {129.12309942204854, 8.949999999999998, -80.12309942204855}, color = {80, 200, 255}, material = "Neon", colision = false, forma = nil, rotacion = {0, 135, 330}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Anillo5", clase = "Part", tamano = {0.7, 9.5, 9.5}, posicion = {114, 10.5, -72}, color = {176, 96, 255}, material = "Glass", colision = false, forma = "Cylinder", rotacion = {0, 90, 90}, transparencia = 0.72, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "AroAnillo49", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {119.1, 10.5, -72.0}, color = {176, 96, 255}, material = "Neon", colision = false, forma = nil, rotacion = {0, 90, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo50", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {118.41672955930063, 13.049999999999999, -72.0}, color = {176, 96, 255}, material = "Neon", colision = false, forma = nil, rotacion = {0, 90, 30}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo51", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {116.55, 14.916729559300636, -72.0}, color = {176, 96, 255}, material = "Neon", colision = false, forma = nil, rotacion = {0, 90, 60}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo52", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {114.0, 15.6, -72.0}, color = {176, 96, 255}, material = "Neon", colision = false, forma = nil, rotacion = {0, 90, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo53", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {111.45, 14.916729559300638, -72.0}, color = {176, 96, 255}, material = "Neon", colision = false, forma = nil, rotacion = {0, 90, 120}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo54", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {109.58327044069937, 13.049999999999999, -72.0}, color = {176, 96, 255}, material = "Neon", colision = false, forma = nil, rotacion = {0, 90, 150}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo55", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {108.9, 10.5, -72.0}, color = {176, 96, 255}, material = "Neon", colision = false, forma = nil, rotacion = {0, 90, 180}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo56", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {109.58327044069937, 7.949999999999999, -72.0}, color = {176, 96, 255}, material = "Neon", colision = false, forma = nil, rotacion = {0, 90, 210}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo57", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {111.45, 6.083270440699365, -72.0}, color = {176, 96, 255}, material = "Neon", colision = false, forma = nil, rotacion = {0, 90, 240}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo58", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {114.0, 5.4, -72.0}, color = {176, 96, 255}, material = "Neon", colision = false, forma = nil, rotacion = {0, 90, 270}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo59", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {116.55, 6.083270440699364, -72.0}, color = {176, 96, 255}, material = "Neon", colision = false, forma = nil, rotacion = {0, 90, 300}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo60", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {118.41672955930063, 7.9499999999999975, -72.0}, color = {176, 96, 255}, material = "Neon", colision = false, forma = nil, rotacion = {0, 90, 330}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Anillo6", clase = "Part", tamano = {0.7, 9.5, 9.5}, posicion = {113, 9.5, -60}, color = {255, 110, 110}, material = "Glass", colision = false, forma = "Cylinder", rotacion = {0, 45, 90}, transparencia = 0.72, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "AroAnillo61", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {116.6062445840514, 9.5, -56.393755415948604}, color = {255, 110, 110}, material = "Neon", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo62", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {116.12309942204855, 12.049999999999999, -56.876900577951446}, color = {255, 110, 110}, material = "Neon", colision = false, forma = nil, rotacion = {0, 45, 30}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo63", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {114.80312229202569, 13.916729559300636, -58.1968777079743}, color = {255, 110, 110}, material = "Neon", colision = false, forma = nil, rotacion = {0, 45, 60}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo64", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {113.0, 14.6, -60.0}, color = {255, 110, 110}, material = "Neon", colision = false, forma = nil, rotacion = {0, 45, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo65", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {111.19687770797431, 13.916729559300638, -61.8031222920257}, color = {255, 110, 110}, material = "Neon", colision = false, forma = nil, rotacion = {0, 45, 120}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo66", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {109.87690057795145, 12.049999999999999, -63.123099422048554}, color = {255, 110, 110}, material = "Neon", colision = false, forma = nil, rotacion = {0, 45, 150}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo67", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {109.3937554159486, 9.5, -63.606244584051396}, color = {255, 110, 110}, material = "Neon", colision = false, forma = nil, rotacion = {0, 45, 180}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo68", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {109.87690057795145, 6.949999999999999, -63.123099422048554}, color = {255, 110, 110}, material = "Neon", colision = false, forma = nil, rotacion = {0, 45, 210}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo69", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {111.19687770797431, 5.083270440699365, -61.8031222920257}, color = {255, 110, 110}, material = "Neon", colision = false, forma = nil, rotacion = {0, 45, 240}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo70", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {113.0, 4.4, -60.0}, color = {255, 110, 110}, material = "Neon", colision = false, forma = nil, rotacion = {0, 45, 270}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo71", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {114.80312229202569, 5.083270440699364, -58.1968777079743}, color = {255, 110, 110}, material = "Neon", colision = false, forma = nil, rotacion = {0, 45, 300}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo72", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {116.12309942204855, 6.9499999999999975, -56.876900577951446}, color = {255, 110, 110}, material = "Neon", colision = false, forma = nil, rotacion = {0, 45, 330}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Anillo7", clase = "Part", tamano = {0.7, 9.5, 9.5}, posicion = {125, 12.5, -63}, color = {255, 230, 90}, material = "Glass", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0.72, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "AroAnillo73", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 12.5, -57.9}, color = {255, 230, 90}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo74", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 15.049999999999999, -58.583270440699366}, color = {255, 230, 90}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 30}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo75", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 16.916729559300634, -60.45}, color = {255, 230, 90}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 60}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo76", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 17.6, -63.0}, color = {255, 230, 90}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo77", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 16.916729559300638, -65.55}, color = {255, 230, 90}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 120}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo78", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 15.049999999999999, -67.41672955930063}, color = {255, 230, 90}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 150}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo79", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 12.5, -68.1}, color = {255, 230, 90}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 180}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo80", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 9.95, -67.41672955930063}, color = {255, 230, 90}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 210}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo81", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 8.083270440699366, -65.55}, color = {255, 230, 90}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 240}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo82", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 7.4, -63.0}, color = {255, 230, 90}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 270}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo83", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 8.083270440699364, -60.45}, color = {255, 230, 90}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 300}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo84", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 9.949999999999998, -58.583270440699366}, color = {255, 230, 90}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 330}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Anillo8", clase = "Part", tamano = {0.7, 9.5, 9.5}, posicion = {125, 8.5, -50}, color = {120, 255, 230}, material = "Glass", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0.72, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "AroAnillo85", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 8.5, -44.9}, color = {120, 255, 230}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo86", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 11.049999999999999, -45.583270440699366}, color = {120, 255, 230}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 30}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo87", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 12.916729559300636, -47.45}, color = {120, 255, 230}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 60}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo88", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 13.6, -50.0}, color = {120, 255, 230}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo89", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 12.916729559300638, -52.55}, color = {120, 255, 230}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 120}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo90", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 11.049999999999999, -54.416729559300634}, color = {120, 255, 230}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 150}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo91", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 8.5, -55.1}, color = {120, 255, 230}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 180}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo92", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 5.949999999999999, -54.416729559300634}, color = {120, 255, 230}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 210}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo93", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 4.083270440699365, -52.550000000000004}, color = {120, 255, 230}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 240}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo94", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 3.4000000000000004, -50.0}, color = {120, 255, 230}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 270}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo95", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 4.083270440699364, -47.45}, color = {120, 255, 230}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 300}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AroAnillo96", clase = "Part", tamano = {0.85, 2.7, 0.85}, posicion = {125.0, 5.9499999999999975, -45.583270440699366}, color = {120, 255, 230}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 330}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Trampolin", clase = "Part", tamano = {0.7, 7.5, 7.5}, posicion = {118, 3.35, -52}, color = {255, 110, 170}, material = "Neon", colision = true, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0.1, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "TrampolinBorde", clase = "Part", tamano = {0.5, 8.6, 8.6}, posicion = {118, 3.15, -52}, color = {250, 250, 252}, material = "SmoothPlastic", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Trampolin2", clase = "Part", tamano = {0.7, 7.5, 7.5}, posicion = {132, 3.35, -52}, color = {80, 200, 255}, material = "Neon", colision = true, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0.1, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "TrampolinBorde2", clase = "Part", tamano = {0.5, 8.6, 8.6}, posicion = {132, 3.15, -52}, color = {250, 250, 252}, material = "SmoothPlastic", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tronco12", clase = "Part", tamano = {1.62, 5.8500000000000005, 1.62}, posicion = {112, 5.880000000000001, -74}, color = {110, 76, 46}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Rama12", clase = "Part", tamano = {0.8, 3.06, 0.8}, posicion = {112.99, 8.58, -74}, color = {110, 76, 46}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, -38}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa34", clase = "Part", tamano = {6.66, 5.760000000000001, 6.66}, posicion = {112, 11.28, -74}, color = {34, 160, 84}, material = "LeafyGrass", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa35", clase = "Part", tamano = {4.32, 3.7800000000000002, 4.32}, posicion = {114.34, 9.84, -72.74}, color = {52, 188, 104}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa36", clase = "Part", tamano = {3.7800000000000002, 3.42, 3.7800000000000002}, posicion = {109.84, 10.2, -75.44}, color = {28, 146, 76}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tronco13", clase = "Part", tamano = {1.62, 5.8500000000000005, 1.62}, posicion = {138, 5.880000000000001, -74}, color = {110, 76, 46}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Rama13", clase = "Part", tamano = {0.8, 3.06, 0.8}, posicion = {138.99, 8.58, -74}, color = {110, 76, 46}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, -38}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa37", clase = "Part", tamano = {6.66, 5.760000000000001, 6.66}, posicion = {138, 11.28, -74}, color = {52, 188, 104}, material = "LeafyGrass", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa38", clase = "Part", tamano = {4.32, 3.7800000000000002, 4.32}, posicion = {140.34, 9.84, -72.74}, color = {28, 146, 76}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa39", clase = "Part", tamano = {3.7800000000000002, 3.42, 3.7800000000000002}, posicion = {135.84, 10.2, -75.44}, color = {39, 174, 96}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Cofre2", clase = "Part", tamano = {3.2, 2.0, 2.4}, posicion = {138, 4.0, -50}, color = {128, 84, 44}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, -20, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "CofreTapa2", clase = "Part", tamano = {3.4, 0.9, 2.6}, posicion = {138, 5.35, -50}, color = {104, 66, 34}, material = "Wood", colision = false, forma = nil, rotacion = {0, -20, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "GemaCofre2", clase = "WedgePart", tamano = {1.2, 1.8, 1.2}, posicion = {138, 6.6, -50}, color = {255, 214, 80}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta17", clase = "WedgePart", tamano = {0.85, 1.1, 0.85}, posicion = {138, 5.3, -50}, color = {255, 214, 80}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaPoste19", clase = "Part", tamano = {0.6, 6.4, 0.6}, posicion = {119, 6.2, -46}, color = {52, 56, 68}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaGlobo19", clase = "Part", tamano = {1.7, 1.7, 1.7}, posicion = {119, 9.9, -46}, color = {255, 226, 160}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.25, luz = { color = {255, 214, 150}, brillo = 1.5, rango = 16 }, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaTecho19", clase = "WedgePart", tamano = {2.4, 0.5, 2.4}, posicion = {119, 10.9, -46}, color = {52, 56, 68}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaPoste20", clase = "Part", tamano = {0.6, 6.4, 0.6}, posicion = {131, 6.2, -46}, color = {52, 56, 68}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaGlobo20", clase = "Part", tamano = {1.7, 1.7, 1.7}, posicion = {131, 9.9, -46}, color = {255, 226, 160}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.25, luz = { color = {255, 214, 150}, brillo = 1.5, rango = 16 }, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaTecho20", clase = "WedgePart", tamano = {2.4, 0.5, 2.4}, posicion = {131, 10.9, -46}, color = {52, 56, 68}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "IslaSuperficie9", clase = "Part", tamano = {2.4, 28, 28}, posicion = {125, 1.8, 58}, color = {82, 196, 118}, material = "Grass", colision = true, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaBorde9", clase = "Part", tamano = {2.0, 31.4, 31.4}, posicion = {125, 0.3999999999999999, 58}, color = {116, 92, 64}, material = "Ground", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono42", clase = "Part", tamano = {3.2, 23.692307692307693, 23.692307692307693}, posicion = {124.55176253848377, -2.0, 57.92089857165232}, color = {92, 98, 88}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono43", clase = "Part", tamano = {3.2, 19.384615384615383, 19.384615384615383}, posicion = {125.20325336979265, -5.1, 58.342927217599986}, color = {78, 84, 74}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono44", clase = "Part", tamano = {3.2, 15.076923076923077, 15.076923076923077}, posicion = {125.25733021460172, -8.2, 57.093004285256065}, color = {92, 98, 88}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono45", clase = "Part", tamano = {3.2, 10.769230769230768, 10.769230769230768}, posicion = {124.11309422784971, -11.3, 58.02177121395636}, color = {78, 84, 74}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono46", clase = "Part", tamano = {3.2, 6.46153846153846, 6.46153846153846}, posicion = {124.68689857782788, -14.4, 58.77309316840396}, color = {92, 98, 88}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca107", clase = "Part", tamano = {3.5248297996217417, 2.8980834246571066, 3.5248297996217417}, posicion = {139.4607761514623, 1.6987823374359479, 60.011455467391364}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca108", clase = "Part", tamano = {2.9645310648831744, 2.9054697700153302, 2.9645310648831744}, posicion = {136.02265133610024, 0.9773170324010767, 67.57398336758361}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca109", clase = "Part", tamano = {3.4507417969696306, 3.2237703565887297, 3.4507417969696306}, posicion = {131.1681333258316, 1.1647713338176273, 71.2330696089292}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca110", clase = "Part", tamano = {4.243118873089447, 3.844396178979455, 4.243118873089447}, posicion = {122.05359140273613, 0.855465074796077, 72.29960406367846}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca111", clase = "Part", tamano = {3.3248236736816255, 2.470862186625976, 3.3248236736816255}, posicion = {114.10654170094853, 1.5249827753614025, 67.72072869114382}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca112", clase = "Part", tamano = {3.524507404636015, 3.0376353397961666, 3.524507404636015}, posicion = {110.40847301095397, 0.44574812163867783, 57.50266698486705}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca113", clase = "Part", tamano = {4.527100889583845, 4.244601486195831, 4.527100889583845}, posicion = {113.62131900639447, 0.5830421580847709, 48.85201558561886}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca114", clase = "Part", tamano = {3.973047852182639, 3.4693153098071976, 3.973047852182639}, posicion = {121.97793461495259, 1.2057869630554134, 43.716193756267266}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca115", clase = "Part", tamano = {4.281450754495526, 3.078985250470079, 4.281450754495526}, posicion = {129.54047111262125, 1.33285492942457, 44.12397311636173}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca116", clase = "Part", tamano = {2.9233846281825597, 2.3406202710695916, 2.9233846281825597}, posicion = {136.74911072594315, 1.090645921573462, 49.33291299515649}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Espuma8", clase = "Part", tamano = {0.5, 35, 35}, posicion = {125, -4.55, 58}, color = {240, 250, 255}, material = "SmoothPlastic", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0.45, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral27", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {125, 2.7199999999999998, 18.0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral28", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {125, 2.7199999999999998, 20.545454545454547}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral29", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {125, 2.7199999999999998, 23.09090909090909}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral30", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {125, 2.7199999999999998, 25.636363636363637}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral31", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {125, 2.7199999999999998, 28.18181818181818}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral32", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {125, 2.7199999999999998, 30.727272727272727}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral33", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {125, 2.7199999999999998, 33.27272727272727}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral34", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {125, 2.7199999999999998, 35.81818181818181}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral35", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {125, 2.7199999999999998, 38.36363636363636}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral36", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {125, 2.7199999999999998, 40.90909090909091}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral37", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {125, 2.7199999999999998, 43.45454545454545}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral38", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {125, 2.7199999999999998, 46.0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda29", clase = "Part", tamano = {0.22, 0.22, 28.0}, posicion = {120.55, 5.5, 32.0}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {90.0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda30", clase = "Part", tamano = {0.22, 0.22, 28.0}, posicion = {120.55, 4.45, 32.0}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {90.0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente63", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {120.55, 4.45, 18.0}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente64", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {120.55, 4.45, 25.636363636363637}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente65", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {120.55, 4.45, 33.27272727272727}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente66", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {120.55, 4.45, 40.90909090909091}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda31", clase = "Part", tamano = {0.22, 0.22, 28.0}, posicion = {129.45, 5.5, 32.0}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {90.0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda32", clase = "Part", tamano = {0.22, 0.22, 28.0}, posicion = {129.45, 4.45, 32.0}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {90.0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente67", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {129.45, 4.45, 18.0}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente68", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {129.45, 4.45, 25.636363636363637}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente69", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {129.45, 4.45, 33.27272727272727}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente70", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {129.45, 4.45, 40.90909090909091}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaPoste21", clase = "Part", tamano = {0.6, 6.4, 0.6}, posicion = {120.55, 6.2, 22}, color = {52, 56, 68}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaGlobo21", clase = "Part", tamano = {1.7, 1.7, 1.7}, posicion = {120.55, 9.9, 22}, color = {255, 226, 160}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.25, luz = { color = {255, 214, 150}, brillo = 1.5, rango = 16 }, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaTecho21", clase = "WedgePart", tamano = {2.4, 0.5, 2.4}, posicion = {120.55, 10.9, 22}, color = {52, 56, 68}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaPoste22", clase = "Part", tamano = {0.6, 6.4, 0.6}, posicion = {129.45, 6.2, 42}, color = {52, 56, 68}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaGlobo22", clase = "Part", tamano = {1.7, 1.7, 1.7}, posicion = {129.45, 9.9, 42}, color = {255, 226, 160}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.25, luz = { color = {255, 214, 150}, brillo = 1.5, rango = 16 }, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaTecho22", clase = "WedgePart", tamano = {2.4, 0.5, 2.4}, posicion = {129.45, 10.9, 42}, color = {52, 56, 68}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "TorrePata", clase = "Part", tamano = {1.1, 17, 1.1}, posicion = {121.6, 11.5, 48.6}, color = {120, 86, 52}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "TorrePata2", clase = "Part", tamano = {1.1, 17, 1.1}, posicion = {121.6, 11.5, 55.4}, color = {120, 86, 52}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "TorrePata3", clase = "Part", tamano = {1.1, 17, 1.1}, posicion = {128.4, 11.5, 48.6}, color = {120, 86, 52}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "TorrePata4", clase = "Part", tamano = {1.1, 17, 1.1}, posicion = {128.4, 11.5, 55.4}, color = {120, 86, 52}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "Mirador", clase = "Part", tamano = {11, 1, 11}, posicion = {125, 20.4, 52}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "MiradorBaranda", clase = "Part", tamano = {11, 0.4, 0.4}, posicion = {125, 22.3, 46.8}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "MiradorBaranda2", clase = "Part", tamano = {0.4, 0.4, 11}, posicion = {119.8, 22.3, 52}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "MiradorBaranda3", clase = "Part", tamano = {11, 0.4, 0.4}, posicion = {125, 22.3, 57.2}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "MiradorBaranda4", clase = "Part", tamano = {0.4, 0.4, 11}, posicion = {130.2, 22.3, 52}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "EscalonTorre", clase = "Part", tamano = {3.4, 0.5, 2.2}, posicion = {129.6, 4.6, 52.0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "EscalonTorre2", clase = "Part", tamano = {3.4, 0.5, 2.2}, posicion = {128.418466197196, 6.449999999999999, 55.07800078925075}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, -42, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "EscalonTorre3", clase = "Part", tamano = {3.4, 0.5, 2.2}, posicion = {125.4808309310312, 8.3, 56.57480071869406}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, -84, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "EscalonTorre4", clase = "Part", tamano = {3.4, 0.5, 2.2}, posicion = {122.29618783945462, 10.15, 55.721478174124755}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, -126, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "EscalonTorre5", clase = "Part", tamano = {3.4, 0.5, 2.2}, posicion = {120.50052103662449, 12.0, 52.95639377776169}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, -168, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "EscalonTorre6", clase = "Part", tamano = {3.4, 0.5, 2.2}, posicion = {121.01628314259159, 13.85, 49.7}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, -210, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "EscalonTorre7", clase = "Part", tamano = {3.4, 0.5, 2.2}, posicion = {123.57852182587524, 15.700000000000001, 47.62514002504229}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, -252, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "EscalonTorre8", clase = "Part", tamano = {3.4, 0.5, 2.2}, posicion = {126.87098855814868, 17.55, 47.79769089484404}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, -294, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "EscalonTorre9", clase = "Part", tamano = {3.4, 0.5, 2.2}, posicion = {129.20230910515596, 19.4, 50.12901144185132}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, -336, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Tobogan", clase = "WedgePart", tamano = {5.2, 1.1, 34}, posicion = {125, 12.2, 72}, color = {255, 110, 170}, material = "SmoothPlastic", colision = true, forma = nil, rotacion = {24, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "ToboganBorde", clase = "WedgePart", tamano = {0.6, 1.7, 34}, posicion = {122.1, 12.9, 72}, color = {255, 190, 220}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {24, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "ToboganBorde2", clase = "WedgePart", tamano = {0.6, 1.7, 34}, posicion = {127.9, 12.9, 72}, color = {255, 190, 220}, material = "SmoothPlastic", colision = false, forma = nil, rotacion = {24, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PiscinaTobogan", clase = "Part", tamano = {0.8, 13, 13}, posicion = {125, 3.4, 90}, color = {80, 200, 255}, material = "Glass", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0.3, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Trampolin3", clase = "Part", tamano = {0.7, 7.5, 7.5}, posicion = {116, 3.35, 66}, color = {255, 110, 170}, material = "Neon", colision = true, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0.1, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "TrampolinBorde3", clase = "Part", tamano = {0.5, 8.6, 8.6}, posicion = {116, 3.15, 66}, color = {250, 250, 252}, material = "SmoothPlastic", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Trampolin4", clase = "Part", tamano = {0.7, 7.5, 7.5}, posicion = {134, 3.35, 66}, color = {120, 230, 120}, material = "Neon", colision = true, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0.1, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "TrampolinBorde4", clase = "Part", tamano = {0.5, 8.6, 8.6}, posicion = {134, 3.15, 66}, color = {250, 250, 252}, material = "SmoothPlastic", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Tronco14", clase = "Part", tamano = {1.53, 5.5249999999999995, 1.53}, posicion = {114, 5.720000000000001, 50}, color = {110, 76, 46}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Rama14", clase = "Part", tamano = {0.8, 2.8899999999999997, 0.8}, posicion = {114.935, 8.27, 50}, color = {110, 76, 46}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, -38}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa40", clase = "Part", tamano = {6.29, 5.44, 6.29}, posicion = {114, 10.82, 50}, color = {39, 174, 96}, material = "LeafyGrass", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa41", clase = "Part", tamano = {4.08, 3.57, 4.08}, posicion = {116.21, 9.46, 51.19}, color = {34, 160, 84}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Copa42", clase = "Part", tamano = {3.57, 3.23, 3.57}, posicion = {111.96, 9.8, 48.64}, color = {52, 188, 104}, material = "LeafyGrass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Cofre3", clase = "Part", tamano = {3.2, 2.0, 2.4}, posicion = {136, 4.0, 48}, color = {128, 84, 44}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 15, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "CofreTapa3", clase = "Part", tamano = {3.4, 0.9, 2.6}, posicion = {136, 5.35, 48}, color = {104, 66, 34}, material = "Wood", colision = false, forma = nil, rotacion = {0, 15, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "GemaCofre3", clase = "WedgePart", tamano = {1.2, 1.8, 1.2}, posicion = {136, 6.6, 48}, color = {255, 214, 80}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta18", clase = "WedgePart", tamano = {0.85, 1.1, 0.85}, posicion = {136, 5.3, 48}, color = {255, 214, 80}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaPoste23", clase = "Part", tamano = {0.6, 6.4, 0.6}, posicion = {119, 6.2, 44}, color = {52, 56, 68}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaGlobo23", clase = "Part", tamano = {1.7, 1.7, 1.7}, posicion = {119, 9.9, 44}, color = {255, 226, 160}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.25, luz = { color = {255, 214, 150}, brillo = 1.5, rango = 16 }, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaTecho23", clase = "WedgePart", tamano = {2.4, 0.5, 2.4}, posicion = {119, 10.9, 44}, color = {52, 56, 68}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaPoste24", clase = "Part", tamano = {0.6, 6.4, 0.6}, posicion = {131, 6.2, 44}, color = {52, 56, 68}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaGlobo24", clase = "Part", tamano = {1.7, 1.7, 1.7}, posicion = {131, 9.9, 44}, color = {255, 226, 160}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.25, luz = { color = {255, 214, 150}, brillo = 1.5, rango = 16 }, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaTecho24", clase = "WedgePart", tamano = {2.4, 0.5, 2.4}, posicion = {131, 10.9, 44}, color = {52, 56, 68}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "IslaSuperficie10", clase = "Part", tamano = {2.4, 30, 30}, posicion = {189, 3.8, -58}, color = {110, 104, 128}, material = "Slate", colision = true, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaBorde10", clase = "Part", tamano = {2.0, 33.4, 33.4}, posicion = {189, 2.4, -58}, color = {88, 80, 92}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono47", clase = "Part", tamano = {3.2, 25.384615384615383, 25.384615384615383}, posicion = {189.5210340197463, 0.0, -58.18836837233793}, color = {58, 52, 66}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono48", clase = "Part", tamano = {3.2, 20.76923076923077, 20.76923076923077}, posicion = {189.59803188087366, -3.1, -57.7528007663804}, color = {44, 38, 52}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono49", clase = "Part", tamano = {3.2, 16.153846153846153, 16.153846153846153}, posicion = {188.92904920070148, -6.2, -58.90298412644988}, color = {58, 52, 66}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono50", clase = "Part", tamano = {3.2, 11.538461538461537, 11.538461538461537}, posicion = {188.9619152292251, -9.3, -57.35954900089605}, color = {44, 38, 52}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "IslaCono51", clase = "Part", tamano = {3.2, 6.923076923076922, 6.923076923076922}, posicion = {189.38138121723148, -12.4, -57.414444171963005}, color = {58, 52, 66}, material = "Rock", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca117", clase = "Part", tamano = {2.995207468872418, 2.812057119455536, 2.995207468872418}, posicion = {204.51520578021945, 3.0673055195403953, -59.624312038201104}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca118", clase = "Part", tamano = {4.035221131347701, 3.785307012621121, 4.035221131347701}, posicion = {202.4427936364126, 3.0104326929634033, -50.084742629021775}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca119", clase = "Part", tamano = {4.575857157002451, 3.3050571322439684, 4.575857157002451}, posicion = {195.2474308358919, 2.782950015522124, -43.705609213724884}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca120", clase = "Part", tamano = {3.1712103745909332, 2.9339007300411786, 3.1712103745909332}, posicion = {183.43404941637553, 3.3162107760942963, -43.426730150695406}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca121", clase = "Part", tamano = {4.417638469164363, 3.554909000110583, 4.417638469164363}, posicion = {175.86358075377748, 3.146228867951698, -49.58605387541168}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca122", clase = "Part", tamano = {2.7683296039507863, 2.3972996669412634, 2.7683296039507863}, posicion = {173.48012073390785, 3.7276456407299947, -59.579033744390344}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca123", clase = "Part", tamano = {4.281765857531584, 3.1149061359526526, 4.281765857531584}, posicion = {176.6739587356691, 3.5445435062451156, -67.56183595080002}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca124", clase = "Part", tamano = {4.326332008215922, 3.189140510204889, 4.326332008215922}, posicion = {186.19194095365603, 3.445326706332661, -73.34518831400402}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca125", clase = "Part", tamano = {3.335163292258974, 3.2805212184603745, 3.335163292258974}, posicion = {194.39030483946672, 3.2978442790423363, -72.63914661917222}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Roca126", clase = "Part", tamano = {3.0335762468310614, 2.8870680337655794, 3.0335762468310614}, posicion = {202.61739157728493, 3.6475215286685563, -65.61095569760391}, color = {105, 100, 112}, material = "Rock", colision = true, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Espuma9", clase = "Part", tamano = {0.5, 37, 37}, posicion = {189, -4.55, -58}, color = {240, 250, 255}, material = "SmoothPlastic", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0.45, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral39", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {189, 4.72, -18.0}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral40", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {189, 4.72, -20.454545454545453}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral41", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {189, 4.72, -22.90909090909091}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral42", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {189, 4.72, -25.363636363636363}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral43", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {189, 4.72, -27.81818181818182}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral44", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {189, 4.72, -30.272727272727273}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral45", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {189, 4.72, -32.72727272727273}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral46", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {189, 4.72, -35.18181818181818}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral47", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {189, 4.72, -37.63636363636364}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral48", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {189, 4.72, -40.09090909090909}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral49", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {189, 4.72, -42.54545454545455}, color = {190, 144, 92}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Plataformas", nombre = "TablonLateral50", clase = "Part", tamano = {9.4, 0.55, 2.15}, posicion = {189, 4.72, -45.0}, color = {176, 132, 84}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda33", clase = "Part", tamano = {0.22, 0.22, 27.0}, posicion = {184.55, 7.5, -31.5}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {90.0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda34", clase = "Part", tamano = {0.22, 0.22, 27.0}, posicion = {184.55, 6.45, -31.5}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {90.0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente71", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {184.55, 6.45, -18.0}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente72", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {184.55, 6.45, -25.363636363636363}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente73", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {184.55, 6.45, -32.72727272727273}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente74", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {184.55, 6.45, -40.09090909090909}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda35", clase = "Part", tamano = {0.22, 0.22, 27.0}, posicion = {193.45, 7.5, -31.5}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {90.0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "Cuerda36", clase = "Part", tamano = {0.22, 0.22, 27.0}, posicion = {193.45, 6.45, -31.5}, color = {214, 196, 160}, material = "Fabric", colision = false, forma = "Cylinder", rotacion = {90.0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente75", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {193.45, 6.45, -18.0}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente76", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {193.45, 6.45, -25.363636363636363}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente77", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {193.45, 6.45, -32.72727272727273}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PostePuente78", clase = "Part", tamano = {0.55, 2.9, 0.55}, posicion = {193.45, 6.45, -40.09090909090909}, color = {120, 86, 52}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaPoste25", clase = "Part", tamano = {0.6, 6.4, 0.6}, posicion = {184.55, 8.2, -22}, color = {52, 56, 68}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaGlobo25", clase = "Part", tamano = {1.7, 1.7, 1.7}, posicion = {184.55, 11.9, -22}, color = {255, 226, 160}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.25, luz = { color = {255, 214, 150}, brillo = 1.5, rango = 16 }, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaTecho25", clase = "WedgePart", tamano = {2.4, 0.5, 2.4}, posicion = {184.55, 12.9, -22}, color = {52, 56, 68}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaPoste26", clase = "Part", tamano = {0.6, 6.4, 0.6}, posicion = {193.45, 8.2, -41}, color = {52, 56, 68}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaGlobo26", clase = "Part", tamano = {1.7, 1.7, 1.7}, posicion = {193.45, 11.9, -41}, color = {255, 226, 160}, material = "Glass", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0.25, luz = { color = {255, 214, 150}, brillo = 1.5, rango = 16 }, fx = nil },
	{ carpeta = "Decoracion", nombre = "FarolaTecho26", clase = "WedgePart", tamano = {2.4, 0.5, 2.4}, posicion = {193.45, 12.9, -41}, color = {52, 56, 68}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "DianaPoste", clase = "Part", tamano = {0.7, 9, 0.7}, posicion = {180, 9.5, -66}, color = {90, 84, 100}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Diana1", clase = "Part", tamano = {6.4, 6.4, 0.7}, posicion = {180, 17.2, -66}, color = {245, 245, 250}, material = "SmoothPlastic", colision = false, forma = "Cylinder", rotacion = {90, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "DianaAnillo", clase = "Part", tamano = {4.4, 4.4, 0.85}, posicion = {180, 17.2, -65.88}, color = {232, 70, 70}, material = "SmoothPlastic", colision = false, forma = "Cylinder", rotacion = {90, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "DianaCentro", clase = "Part", tamano = {2.2, 2.2, 1.0}, posicion = {180, 17.2, -65.78}, color = {255, 214, 80}, material = "Neon", colision = false, forma = "Cylinder", rotacion = {90, 0, 0}, transparencia = 0, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "DianaPoste2", clase = "Part", tamano = {0.7, 12, 0.7}, posicion = {189, 11.0, -70}, color = {90, 84, 100}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Diana2", clase = "Part", tamano = {6.4, 6.4, 0.7}, posicion = {189, 20.2, -70}, color = {245, 245, 250}, material = "SmoothPlastic", colision = false, forma = "Cylinder", rotacion = {90, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "DianaAnillo2", clase = "Part", tamano = {4.4, 4.4, 0.85}, posicion = {189, 20.2, -69.88}, color = {232, 70, 70}, material = "SmoothPlastic", colision = false, forma = "Cylinder", rotacion = {90, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "DianaCentro2", clase = "Part", tamano = {2.2, 2.2, 1.0}, posicion = {189, 20.2, -69.78}, color = {255, 214, 80}, material = "Neon", colision = false, forma = "Cylinder", rotacion = {90, 0, 0}, transparencia = 0, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "DianaPoste3", clase = "Part", tamano = {0.7, 9, 0.7}, posicion = {198, 9.5, -66}, color = {90, 84, 100}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Diana3", clase = "Part", tamano = {6.4, 6.4, 0.7}, posicion = {198, 17.2, -66}, color = {245, 245, 250}, material = "SmoothPlastic", colision = false, forma = "Cylinder", rotacion = {90, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "DianaAnillo3", clase = "Part", tamano = {4.4, 4.4, 0.85}, posicion = {198, 17.2, -65.88}, color = {232, 70, 70}, material = "SmoothPlastic", colision = false, forma = "Cylinder", rotacion = {90, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "DianaCentro3", clase = "Part", tamano = {2.2, 2.2, 1.0}, posicion = {198, 17.2, -65.78}, color = {255, 214, 80}, material = "Neon", colision = false, forma = "Cylinder", rotacion = {90, 0, 0}, transparencia = 0, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "DianaPoste4", clase = "Part", tamano = {0.7, 14, 0.7}, posicion = {183, 12.0, -58}, color = {90, 84, 100}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Diana4", clase = "Part", tamano = {6.4, 6.4, 0.7}, posicion = {183, 22.2, -58}, color = {245, 245, 250}, material = "SmoothPlastic", colision = false, forma = "Cylinder", rotacion = {90, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "DianaAnillo4", clase = "Part", tamano = {4.4, 4.4, 0.85}, posicion = {183, 22.2, -57.88}, color = {232, 70, 70}, material = "SmoothPlastic", colision = false, forma = "Cylinder", rotacion = {90, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "DianaCentro4", clase = "Part", tamano = {2.2, 2.2, 1.0}, posicion = {183, 22.2, -57.78}, color = {255, 214, 80}, material = "Neon", colision = false, forma = "Cylinder", rotacion = {90, 0, 0}, transparencia = 0, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "DianaPoste5", clase = "Part", tamano = {0.7, 14, 0.7}, posicion = {195, 12.0, -58}, color = {90, 84, 100}, material = "Metal", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Diana5", clase = "Part", tamano = {6.4, 6.4, 0.7}, posicion = {195, 22.2, -58}, color = {245, 245, 250}, material = "SmoothPlastic", colision = false, forma = "Cylinder", rotacion = {90, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "DianaAnillo5", clase = "Part", tamano = {4.4, 4.4, 0.85}, posicion = {195, 22.2, -57.88}, color = {232, 70, 70}, material = "SmoothPlastic", colision = false, forma = "Cylinder", rotacion = {90, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "DianaCentro5", clase = "Part", tamano = {2.2, 2.2, 1.0}, posicion = {195, 22.2, -57.78}, color = {255, 214, 80}, material = "Neon", colision = false, forma = "Cylinder", rotacion = {90, 0, 0}, transparencia = 0, luz = nil, fx = "brillo" },
	{ carpeta = "Actividades", nombre = "Cofre4", clase = "Part", tamano = {3.2, 2.0, 2.4}, posicion = {178, 6.0, -48}, color = {128, 84, 44}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 30, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "CofreTapa4", clase = "Part", tamano = {3.4, 0.9, 2.6}, posicion = {178, 7.35, -48}, color = {104, 66, 34}, material = "Wood", colision = false, forma = nil, rotacion = {0, 30, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "GemaCofre4", clase = "WedgePart", tamano = {1.2, 1.8, 1.2}, posicion = {178, 8.6, -48}, color = {255, 214, 80}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta19", clase = "WedgePart", tamano = {0.85, 1.1, 0.85}, posicion = {178, 7.3, -48}, color = {255, 214, 80}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaPoste15", clase = "Part", tamano = {0.7, 4.6, 0.7}, posicion = {182, 7.3, -46}, color = {96, 64, 38}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaCopa15", clase = "Part", tamano = {1.5, 0.8, 1.5}, posicion = {182, 9.8, -46}, color = {70, 70, 80}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlama15", clase = "Part", tamano = {1.5, 2.0, 1.5}, posicion = {182, 10.8, -46}, color = {255, 176, 66}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = { color = {255, 170, 80}, brillo = 1.6, rango = 15 }, fx = "fuego" },
	{ carpeta = "Decoracion", nombre = "AntorchaPoste16", clase = "Part", tamano = {0.7, 4.6, 0.7}, posicion = {196, 7.3, -46}, color = {96, 64, 38}, material = "Wood", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaCopa16", clase = "Part", tamano = {1.5, 0.8, 1.5}, posicion = {196, 9.8, -46}, color = {70, 70, 80}, material = "Metal", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "AntorchaLlama16", clase = "Part", tamano = {1.5, 2.0, 1.5}, posicion = {196, 10.8, -46}, color = {255, 176, 66}, material = "Neon", colision = false, forma = "Ball", rotacion = {0, 0, 0}, transparencia = 0, luz = { color = {255, 170, 80}, brillo = 1.6, rango = 15 }, fx = "fuego" },
	{ carpeta = "Actividades", nombre = "Cofre5", clase = "Part", tamano = {3.2, 2.0, 2.4}, posicion = {16, 2.0, -16}, color = {128, 84, 44}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "CofreTapa5", clase = "Part", tamano = {3.4, 0.9, 2.6}, posicion = {16, 3.35, -16}, color = {104, 66, 34}, material = "Wood", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "GemaCofre5", clase = "WedgePart", tamano = {1.2, 1.8, 1.2}, posicion = {16, 4.6, -16}, color = {255, 214, 80}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta20", clase = "WedgePart", tamano = {0.85, 1.1, 0.85}, posicion = {16, 3.3, -16}, color = {255, 214, 80}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Cofre6", clase = "Part", tamano = {3.2, 2.0, 2.4}, posicion = {76, 2.0, -14}, color = {128, 84, 44}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 40, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "CofreTapa6", clase = "Part", tamano = {3.4, 0.9, 2.6}, posicion = {76, 3.35, -14}, color = {104, 66, 34}, material = "Wood", colision = false, forma = nil, rotacion = {0, 40, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "GemaCofre6", clase = "WedgePart", tamano = {1.2, 1.8, 1.2}, posicion = {76, 4.6, -14}, color = {255, 214, 80}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta21", clase = "WedgePart", tamano = {0.85, 1.1, 0.85}, posicion = {76, 3.3, -14}, color = {255, 214, 80}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Cofre7", clase = "Part", tamano = {3.2, 2.0, 2.4}, posicion = {112, 4.0, 15}, color = {128, 84, 44}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, -25, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "CofreTapa7", clase = "Part", tamano = {3.4, 0.9, 2.6}, posicion = {112, 5.35, 15}, color = {104, 66, 34}, material = "Wood", colision = false, forma = nil, rotacion = {0, -25, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "GemaCofre7", clase = "WedgePart", tamano = {1.2, 1.8, 1.2}, posicion = {112, 6.6, 15}, color = {255, 214, 80}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta22", clase = "WedgePart", tamano = {0.85, 1.1, 0.85}, posicion = {112, 5.3, 15}, color = {255, 214, 80}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Cofre8", clase = "Part", tamano = {3.2, 2.0, 2.4}, posicion = {202, 6.0, 14}, color = {128, 84, 44}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 20, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "CofreTapa8", clase = "Part", tamano = {3.4, 0.9, 2.6}, posicion = {202, 7.35, 14}, color = {104, 66, 34}, material = "Wood", colision = false, forma = nil, rotacion = {0, 20, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "GemaCofre8", clase = "WedgePart", tamano = {1.2, 1.8, 1.2}, posicion = {202, 8.6, 14}, color = {255, 214, 80}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta23", clase = "WedgePart", tamano = {0.85, 1.1, 0.85}, posicion = {202, 7.3, 14}, color = {255, 214, 80}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Cofre9", clase = "Part", tamano = {3.2, 2.0, 2.4}, posicion = {266, 8.0, -13}, color = {128, 84, 44}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, -35, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "CofreTapa9", clase = "Part", tamano = {3.4, 0.9, 2.6}, posicion = {266, 9.35, -13}, color = {104, 66, 34}, material = "Wood", colision = false, forma = nil, rotacion = {0, -35, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "GemaCofre9", clase = "WedgePart", tamano = {1.2, 1.8, 1.2}, posicion = {266, 10.6, -13}, color = {255, 214, 80}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta24", clase = "WedgePart", tamano = {0.85, 1.1, 0.85}, posicion = {266, 9.299999999999999, -13}, color = {255, 214, 80}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Cofre10", clase = "Part", tamano = {3.2, 2.0, 2.4}, posicion = {330, 10.0, 13}, color = {128, 84, 44}, material = "WoodPlanks", colision = true, forma = nil, rotacion = {0, 15, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "CofreTapa10", clase = "Part", tamano = {3.4, 0.9, 2.6}, posicion = {330, 11.35, 13}, color = {104, 66, 34}, material = "Wood", colision = false, forma = nil, rotacion = {0, 15, 0}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "GemaCofre10", clase = "WedgePart", tamano = {1.2, 1.8, 1.2}, posicion = {330, 12.6, 13}, color = {255, 214, 80}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = nil, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta25", clase = "WedgePart", tamano = {0.85, 1.1, 0.85}, posicion = {330, 11.299999999999999, 13}, color = {255, 214, 80}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "PadMision", clase = "Part", tamano = {7, 0.8, 7}, posicion = {0, 1.45, 17.5}, color = {120, 230, 120}, material = "Neon", colision = true, forma = nil, rotacion = {0, 0, 0}, transparencia = 0.12, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Trampolin5", clase = "Part", tamano = {0.7, 7.5, 7.5}, posicion = {-16, 1.35, 6}, color = {120, 230, 120}, material = "Neon", colision = true, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0.1, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "TrampolinBorde5", clase = "Part", tamano = {0.5, 8.6, 8.6}, posicion = {-16, 1.15, 6}, color = {250, 250, 252}, material = "SmoothPlastic", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Actividades", nombre = "Trampolin6", clase = "Part", tamano = {0.7, 7.5, 7.5}, posicion = {317, 9.35, 14}, color = {255, 150, 210}, material = "Neon", colision = true, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0.1, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "TrampolinBorde6", clase = "Part", tamano = {0.5, 8.6, 8.6}, posicion = {317, 9.15, 14}, color = {250, 250, 252}, material = "SmoothPlastic", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PedestalCristal", clase = "Part", tamano = {0.55, 4.6, 4.6}, posicion = {55, 0.4500000000000002, -8}, color = {200, 196, 190}, material = "Marble", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Cristales", nombre = "CristalPlaya1", clase = "WedgePart", tamano = {2.28, 3.42, 2.28}, posicion = {55, 3.2, -8}, color = {72, 219, 251}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = { color = {72, 219, 251}, brillo = 1.1, rango = 11 }, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta26", clase = "WedgePart", tamano = {1.615, 2.09, 1.615}, posicion = {55, 0.7300000000000004, -8}, color = {72, 219, 251}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PedestalCristal2", clase = "Part", tamano = {0.55, 4.6, 4.6}, posicion = {63, 0.4500000000000002, 0}, color = {200, 196, 190}, material = "Marble", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Cristales", nombre = "CristalPlaya2", clase = "WedgePart", tamano = {2.28, 3.42, 2.28}, posicion = {63, 3.2, 0}, color = {72, 219, 251}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = { color = {72, 219, 251}, brillo = 1.1, rango = 11 }, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta27", clase = "WedgePart", tamano = {1.615, 2.09, 1.615}, posicion = {63, 0.7300000000000004, 0}, color = {72, 219, 251}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PedestalCristal3", clase = "Part", tamano = {0.55, 4.6, 4.6}, posicion = {71, 0.4500000000000002, 8}, color = {200, 196, 190}, material = "Marble", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Cristales", nombre = "CristalPlaya3", clase = "WedgePart", tamano = {2.28, 3.42, 2.28}, posicion = {71, 3.2, 8}, color = {72, 219, 251}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = { color = {72, 219, 251}, brillo = 1.1, rango = 11 }, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta28", clase = "WedgePart", tamano = {1.615, 2.09, 1.615}, posicion = {71, 0.7300000000000004, 8}, color = {72, 219, 251}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PedestalCristal4", clase = "Part", tamano = {0.55, 4.6, 4.6}, posicion = {116, 2.45, -9}, color = {200, 196, 190}, material = "Marble", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Cristales", nombre = "CristalBosque1", clase = "WedgePart", tamano = {2.4, 3.6, 2.4}, posicion = {116, 5.2, -9}, color = {46, 230, 130}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = { color = {46, 230, 130}, brillo = 1.1, rango = 11 }, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta29", clase = "WedgePart", tamano = {1.7, 2.2, 1.7}, posicion = {116, 2.6, -9}, color = {46, 230, 130}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PedestalCristal5", clase = "Part", tamano = {0.55, 4.6, 4.6}, posicion = {125, 2.45, 0}, color = {200, 196, 190}, material = "Marble", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Cristales", nombre = "CristalBosque2", clase = "WedgePart", tamano = {2.4, 3.6, 2.4}, posicion = {125, 5.2, 0}, color = {46, 230, 130}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = { color = {46, 230, 130}, brillo = 1.1, rango = 11 }, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta30", clase = "WedgePart", tamano = {1.7, 2.2, 1.7}, posicion = {125, 2.6, 0}, color = {46, 230, 130}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PedestalCristal6", clase = "Part", tamano = {0.55, 4.6, 4.6}, posicion = {134, 2.45, 9}, color = {200, 196, 190}, material = "Marble", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Cristales", nombre = "CristalBosque3", clase = "WedgePart", tamano = {2.4, 3.6, 2.4}, posicion = {134, 5.2, 9}, color = {46, 230, 130}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = { color = {46, 230, 130}, brillo = 1.1, rango = 11 }, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta31", clase = "WedgePart", tamano = {1.7, 2.2, 1.7}, posicion = {134, 2.6, 9}, color = {46, 230, 130}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PedestalCristal7", clase = "Part", tamano = {0.55, 4.6, 4.6}, posicion = {180, 4.45, -9}, color = {200, 196, 190}, material = "Marble", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Cristales", nombre = "CristalVolcan1", clase = "WedgePart", tamano = {2.52, 3.7800000000000002, 2.52}, posicion = {180, 7.2, -9}, color = {255, 170, 0}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = { color = {255, 170, 0}, brillo = 1.1, rango = 11 }, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta32", clase = "WedgePart", tamano = {1.785, 2.3100000000000005, 1.785}, posicion = {180, 4.47, -9}, color = {255, 170, 0}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PedestalCristal8", clase = "Part", tamano = {0.55, 4.6, 4.6}, posicion = {189, 4.45, 0}, color = {200, 196, 190}, material = "Marble", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Cristales", nombre = "CristalVolcan2", clase = "WedgePart", tamano = {2.52, 3.7800000000000002, 2.52}, posicion = {189, 7.2, 0}, color = {255, 170, 0}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = { color = {255, 170, 0}, brillo = 1.1, rango = 11 }, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta33", clase = "WedgePart", tamano = {1.785, 2.3100000000000005, 1.785}, posicion = {189, 4.47, 0}, color = {255, 170, 0}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PedestalCristal9", clase = "Part", tamano = {0.55, 4.6, 4.6}, posicion = {198, 4.45, 9}, color = {200, 196, 190}, material = "Marble", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Cristales", nombre = "CristalVolcan3", clase = "WedgePart", tamano = {2.52, 3.7800000000000002, 2.52}, posicion = {198, 7.2, 9}, color = {255, 170, 0}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = { color = {255, 170, 0}, brillo = 1.1, rango = 11 }, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta34", clase = "WedgePart", tamano = {1.785, 2.3100000000000005, 1.785}, posicion = {198, 4.47, 9}, color = {255, 170, 0}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PedestalCristal10", clase = "Part", tamano = {0.55, 4.6, 4.6}, posicion = {244, 6.449999999999999, -9}, color = {200, 196, 190}, material = "Marble", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Cristales", nombre = "CristalCueva1", clase = "WedgePart", tamano = {2.64, 3.9600000000000004, 2.64}, posicion = {244, 9.2, -9}, color = {176, 96, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = { color = {176, 96, 255}, brillo = 1.1, rango = 11 }, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta35", clase = "WedgePart", tamano = {1.87, 2.4200000000000004, 1.87}, posicion = {244, 6.339999999999999, -9}, color = {176, 96, 255}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PedestalCristal11", clase = "Part", tamano = {0.55, 4.6, 4.6}, posicion = {253, 6.449999999999999, 0}, color = {200, 196, 190}, material = "Marble", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Cristales", nombre = "CristalCueva2", clase = "WedgePart", tamano = {2.64, 3.9600000000000004, 2.64}, posicion = {253, 9.2, 0}, color = {176, 96, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = { color = {176, 96, 255}, brillo = 1.1, rango = 11 }, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta36", clase = "WedgePart", tamano = {1.87, 2.4200000000000004, 1.87}, posicion = {253, 6.339999999999999, 0}, color = {176, 96, 255}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PedestalCristal12", clase = "Part", tamano = {0.55, 4.6, 4.6}, posicion = {262, 6.449999999999999, 9}, color = {200, 196, 190}, material = "Marble", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Cristales", nombre = "CristalCueva3", clase = "WedgePart", tamano = {2.64, 3.9600000000000004, 2.64}, posicion = {262, 9.2, 9}, color = {176, 96, 255}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = { color = {176, 96, 255}, brillo = 1.1, rango = 11 }, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta37", clase = "WedgePart", tamano = {1.87, 2.4200000000000004, 1.87}, posicion = {262, 6.339999999999999, 9}, color = {176, 96, 255}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PedestalCristal13", clase = "Part", tamano = {0.55, 4.6, 4.6}, posicion = {308, 8.45, -9}, color = {200, 196, 190}, material = "Marble", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Cristales", nombre = "CristalCielo1", clase = "WedgePart", tamano = {2.76, 4.14, 2.76}, posicion = {308, 11.2, -9}, color = {255, 120, 200}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = { color = {255, 120, 200}, brillo = 1.1, rango = 11 }, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta38", clase = "WedgePart", tamano = {1.9549999999999998, 2.53, 1.9549999999999998}, posicion = {308, 8.209999999999999, -9}, color = {255, 120, 200}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PedestalCristal14", clase = "Part", tamano = {0.55, 4.6, 4.6}, posicion = {317, 8.45, 0}, color = {200, 196, 190}, material = "Marble", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Cristales", nombre = "CristalCielo2", clase = "WedgePart", tamano = {2.76, 4.14, 2.76}, posicion = {317, 11.2, 0}, color = {255, 120, 200}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = { color = {255, 120, 200}, brillo = 1.1, rango = 11 }, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta39", clase = "WedgePart", tamano = {1.9549999999999998, 2.53, 1.9549999999999998}, posicion = {317, 8.209999999999999, 0}, color = {255, 120, 200}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Decoracion", nombre = "PedestalCristal15", clase = "Part", tamano = {0.55, 4.6, 4.6}, posicion = {326, 8.45, 9}, color = {200, 196, 190}, material = "Marble", colision = false, forma = "Cylinder", rotacion = {0, 0, 90}, transparencia = 0, luz = nil, fx = nil },
	{ carpeta = "Cristales", nombre = "CristalCielo3", clase = "WedgePart", tamano = {2.76, 4.14, 2.76}, posicion = {326, 11.2, 9}, color = {255, 120, 200}, material = "Glass", colision = false, forma = nil, rotacion = {0, 45, 0}, transparencia = 0.15, luz = { color = {255, 120, 200}, brillo = 1.1, rango = 11 }, fx = "brillo" },
	{ carpeta = "Decoracion", nombre = "GemaPunta40", clase = "WedgePart", tamano = {1.9549999999999998, 2.53, 1.9549999999999998}, posicion = {326, 8.209999999999999, 9}, color = {255, 120, 200}, material = "Glass", colision = false, forma = nil, rotacion = {180, 45, 0}, transparencia = 0.15, luz = nil, fx = nil },
	{ carpeta = "Centinelas", nombre = "CentinelaBosque", clase = "Part", tamano = {4, 7, 4}, posicion = {125, 6.5, 0}, color = {200, 40, 60}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0.08, luz = { color = {255, 70, 70}, brillo = 1.7, rango = 14 }, fx = "brillo" },
	{ carpeta = "Centinelas", nombre = "CentinelaVolcan", clase = "Part", tamano = {4, 7, 4}, posicion = {189, 8.5, 0}, color = {255, 80, 30}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0.08, luz = { color = {255, 70, 70}, brillo = 1.7, rango = 14 }, fx = "brillo" },
	{ carpeta = "Centinelas", nombre = "CentinelaCueva", clase = "Part", tamano = {4, 7, 4}, posicion = {253, 10.5, 0}, color = {150, 70, 230}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0.08, luz = { color = {255, 70, 70}, brillo = 1.7, rango = 14 }, fx = "brillo" },
	{ carpeta = "Centinelas", nombre = "CentinelaCielo", clase = "Part", tamano = {4, 7, 4}, posicion = {317, 12.5, 0}, color = {255, 60, 170}, material = "Neon", colision = false, forma = nil, rotacion = {0, 0, 0}, transparencia = 0.08, luz = { color = {255, 70, 70}, brillo = 1.7, rango = 14 }, fx = "brillo" },
}

local HUD_FUENTE = [==[
-- Isla Prisma v0.4: HUD del jugador (degradados y bordes) (LocalScript en StarterGui).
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
	esquina.CornerRadius = UDim.new(0, 14)
	esquina.Parent = marco
	local degradado = Instance.new("UIGradient")
	degradado.Color = ColorSequence.new(
		Color3.new(math.min(1, fondo.R * 1.45 + 0.08),
			math.min(1, fondo.G * 1.45 + 0.08),
			math.min(1, fondo.B * 1.45 + 0.08)),
		Color3.new(fondo.R * 0.55, fondo.G * 0.55, fondo.B * 0.55))
	degradado.Rotation = 90
	degradado.Parent = marco
	local borde = Instance.new("UIStroke")
	borde.Color = Color3.fromRGB(255, 255, 255)
	borde.Transparency = 0.55
	borde.Thickness = 1.6
	borde.Parent = marco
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
local mision = etiqueta("Mision", UDim2.new(0.05, 0, 1, -138), UDim2.new(0.9, 0, 0, 52),
	"Mision diaria", Color3.fromRGB(24, 96, 52))
local objetivo = etiqueta("Objetivo", UDim2.new(0.05, 0, 1, -76), UDim2.new(0.9, 0, 0, 58),
	"Objetivo: recoge un cristal", Color3.fromRGB(20, 20, 40))

local stats = jugador:WaitForChild("leaderstats")
local function actualizar()
	monedas.Text = "\240\159\170\153 Monedas: " .. stats.Monedas.Value
	local cantidad = jugador:GetAttribute("CargaCantidad") or 0
	local capacidad = jugador:GetAttribute("Capacidad") or 1
	local valor = jugador:GetAttribute("CargaValor") or 0
	if cantidad > 0 then
		carga.Text = "\240\159\146\142 Cristales: " .. cantidad .. "/" .. capacidad .. " (+" .. valor .. ")"
	else
		carga.Text = "\240\159\146\142 Cristales: 0/" .. capacidad
	end
	local costoVel = jugador:GetAttribute("CostoVelocidad") or 0
	local costoMoc = jugador:GetAttribute("CostoMochila") or 0
	local textoVel = costoVel > 0 and ("\226\154\161 Velocidad: " .. costoVel) or "\226\154\161 Velocidad: MAX"
	local textoMoc = costoMoc > 0 and ("\240\159\142\146 Mochila: " .. costoMoc) or "\240\159\142\146 Mochila: MAX"
	mejoras.Text = textoVel .. "  |  " .. textoMoc
	ingreso.Text = "\240\159\143\155 Altar: +" .. (jugador:GetAttribute("IngresoPasivo") or 0) .. "/min"
	local textoEvento = jugador:GetAttribute("Evento") or ""
	evento.Text = textoEvento ~= "" and ("\240\159\140\167 " .. textoEvento) or ""
	evento.Visible = textoEvento ~= ""
	mision.Text = "\240\159\147\133 " .. (jugador:GetAttribute("Mision") or "Mision diaria")
	objetivo.Text = "\240\159\142\175 " .. (jugador:GetAttribute("Objetivo") or "Objetivo: recoge un cristal")
end

stats.Monedas.Changed:Connect(actualizar)
for _, atributo in ipairs({ "CargaCantidad", "CargaValor", "Capacidad",
	"CostoVelocidad", "CostoMochila", "Objetivo", "IngresoPasivo", "Evento", "Mision" }) do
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


local function aplicarLuz(parte, datos)
	if not datos.luz or parte:FindFirstChild("LuzVisual") then return end
	local luz = Instance.new("PointLight")
	luz.Name = "LuzVisual"
	luz.Color = Color3.fromRGB(datos.luz.color[1], datos.luz.color[2], datos.luz.color[3])
	luz.Brightness = datos.luz.brillo
	luz.Range = datos.luz.rango
	luz.Parent = parte
end

local TEXTURAS_FX = {
	fuego = "rbxasset://textures/particles/fire_main.dds",
	humo = "rbxasset://textures/particles/smoke_main.dds",
	brillo = "rbxasset://textures/particles/sparkles_main.dds",
	ceniza = "rbxasset://textures/particles/smoke_main.dds",
	niebla = "rbxasset://textures/particles/smoke_main.dds",
}

local function aplicarFx(parte, datos)
	if not datos.fx or parte:FindFirstChild("FxVisual") then return end
	local emisor = Instance.new("ParticleEmitter")
	emisor.Name = "FxVisual"
	emisor.Texture = TEXTURAS_FX[datos.fx] or TEXTURAS_FX.brillo
	emisor.LightEmission = datos.fx == "niebla" and 0 or 0.85
	emisor.Rate = datos.fx == "fuego" and 14 or (datos.fx == "brillo" and 7 or 4)
	emisor.Lifetime = NumberRange.new(0.7, 1.5)
	emisor.Speed = NumberRange.new(datos.fx == "fuego" and 2.4 or 0.7,
		datos.fx == "fuego" and 3.8 or 1.4)
	emisor.SpreadAngle = Vector2.new(24, 24)
	emisor.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, datos.fx == "niebla" and 5 or 1.1),
		NumberSequenceKeypoint.new(1, datos.fx == "niebla" and 8 or 0.25),
	})
	emisor.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, datos.fx == "niebla" and 0.72 or 0.25),
		NumberSequenceKeypoint.new(1, 1),
	})
	emisor.Color = ColorSequence.new(parte.Color)
	emisor.Parent = parte
end

local function iluminacionCinematografica()
	Lighting.ClockTime = 17.35 -- hora dorada
	Lighting.Brightness = 2.6
	Lighting.Ambient = Color3.fromRGB(96, 92, 124)
	Lighting.OutdoorAmbient = Color3.fromRGB(152, 148, 178)
	Lighting.FogColor = Color3.fromRGB(196, 206, 235)
	Lighting.FogStart = 260
	Lighting.FogEnd = 640
	Lighting.GlobalShadows = true
	Lighting.EnvironmentDiffuseScale = 0.65
	Lighting.EnvironmentSpecularScale = 0.9
	local function efecto(clase, nombre, propiedades)
		local e = Lighting:FindFirstChild(nombre)
		if not e then
			e = Instance.new(clase)
			e.Name = nombre
			e.Parent = Lighting
		end
		for propiedad, valor in pairs(propiedades) do
			e[propiedad] = valor
		end
	end
	efecto("Atmosphere", "AtmosferaPrisma", {
		Density = 0.32, Offset = 0.18,
		Color = Color3.fromRGB(214, 226, 248),
		Decay = Color3.fromRGB(96, 116, 168), Glare = 0.35, Haze = 1.6,
	})
	efecto("BloomEffect", "BrilloPrisma", {
		Intensity = 0.55, Size = 42, Threshold = 0.82,
	})
	efecto("SunRaysEffect", "RayosPrisma", { Intensity = 0.14, Spread = 0.75 })
	efecto("ColorCorrectionEffect", "ColorPrisma", {
		Brightness = 0.03, Contrast = 0.09, Saturation = 0.16,
		TintColor = Color3.fromRGB(255, 244, 228),
	})
	efecto("DepthOfFieldEffect", "FocoPrisma", {
		FarIntensity = 0.32, FocusDistance = 90, InFocusRadius = 70,
		NearIntensity = 0.08,
	})
	efecto("Sky", "CieloPrisma", {
		CelestialBodiesShown = true, SunAngularSize = 13, MoonAngularSize = 9,
	})
end
iluminacionCinematografica()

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
		parte.CFrame = CFrame.new(datos.posicion[1], datos.posicion[2], datos.posicion[3])
			* CFrame.Angles(math.rad(datos.rotacion[1]), math.rad(datos.rotacion[2]),
				math.rad(datos.rotacion[3]))
		parte.Color = Color3.fromRGB(datos.color[1], datos.color[2], datos.color[3])
		parte.Material = Enum.Material[datos.material]
		parte.Transparency = datos.transparencia or 0
		parte.Anchored = true
		parte.CanCollide = datos.colision
		parte.CastShadow = datos.transparencia < 0.6
		if datos.forma and parte:IsA("Part") then
			parte.Shape = Enum.PartType[datos.forma]
		end
		if datos.clase == "SpawnLocation" then
			parte.Neutral = true
		end
		aplicarLuz(parte, datos)
		aplicarFx(parte, datos)
		parte.Parent = padre
	end
	print("Isla Prisma: mapa creado")
end

-- Iluminacion cinematografica aplicada arriba (hora dorada).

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
letrero(raiz:WaitForChild("Actividades"):WaitForChild("PadPesca"), "PUERTO DE PESCA", 9)
letrero(raiz:WaitForChild("Actividades"):WaitForChild("PadCarrera"), "ISLA DE LA CARRERA", 9)
letrero(raiz:WaitForChild("Plataformas"):WaitForChild("Spawn"),
	"TUTORIAL: cruza el puente, recoge un cristal y traelo al altar", 7)

-- Si el mapa vino del .rbxlx, las luces/particulas ya vienen en el archivo;
-- este repaso solo rellena lo que falte usando la misma tabla.
do
	local porNombre = {}
	for _, datos in ipairs(PARTES) do
		if datos.luz or datos.fx then
			porNombre[datos.nombre] = datos
		end
	end
	for _, parte in ipairs(raiz:GetDescendants()) do
		if parte:IsA("BasePart") and porNombre[parte.Name] then
			aplicarLuz(parte, porNombre[parte.Name])
			aplicarFx(parte, porNombre[parte.Name])
		end
	end
end

-- Cristal gigante del altar: flota y gira sobre el templo.
task.spawn(function()
	local cristal = raiz:WaitForChild("Altar"):WaitForChild("CristalAltar")
	local base = cristal.CFrame
	local t = 0
	while cristal.Parent do
		local paso = task.wait(0.05)
		t += paso
		cristal.CFrame = CFrame.new(base.Position + Vector3.new(0, math.sin(t * 1.4) * 0.55, 0))
			* CFrame.Angles(0, t * 0.7, 0)
	end
end)

-- Modelo propio de centinela: ojos brillantes y anillo, soldados al cuerpo
-- para que se muevan con el sin tocar su logica de persecucion.
local function vestirCentinela(centinela)
	if centinela:FindFirstChild("OjoIzquierdo") then return end
	local function pieza(nombre, tamano, desplazamiento, color, forma)
		local p = Instance.new("Part")
		p.Name = nombre
		p.Size = tamano
		p.Color = color
		p.Material = Enum.Material.Neon
		p.Anchored = false
		p.CanCollide = false
		p.CanTouch = false
		p.Massless = true
		if forma then p.Shape = forma end
		p.CFrame = centinela.CFrame * CFrame.new(desplazamiento)
		local soldadura = Instance.new("WeldConstraint")
		soldadura.Part0 = centinela
		soldadura.Part1 = p
		soldadura.Parent = p
		p.Parent = centinela
		return p
	end
	pieza("OjoIzquierdo", Vector3.new(0.85, 0.85, 0.4),
		Vector3.new(-1.05, 1.7, -2.05), Color3.fromRGB(255, 240, 160),
		Enum.PartType.Ball)
	pieza("OjoDerecho", Vector3.new(0.85, 0.85, 0.4),
		Vector3.new(1.05, 1.7, -2.05), Color3.fromRGB(255, 240, 160),
		Enum.PartType.Ball)
	local anillo = pieza("AnilloCentinela", Vector3.new(0.45, 7.6, 7.6),
		Vector3.new(0, -0.4, 0), centinela.Color, Enum.PartType.Cylinder)
	anillo.Transparency = 0.35
	pieza("CoronaCentinela", Vector3.new(2.6, 2.2, 2.6),
		Vector3.new(0, 4.4, 0), centinela.Color, nil)
end
for _, centinela in ipairs(raiz:WaitForChild("Centinelas"):GetChildren()) do
	if centinela:IsA("BasePart") then
		vestirCentinela(centinela)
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


local function fechaHoy()
	return os.date("!%Y-%m-%d")
end

local function asegurarMision(datos)
	if not datos.mision or datos.mision.fecha ~= fechaHoy() then
		datos.mision = { fecha = fechaHoy(), entregas = 0, anillos = 0,
			pesca = 0, cofres = 0, reclamada = false }
	end
	return datos.mision
end

local function textoMision(jugador)
	local datos = datosJugador[jugador]
	if not datos then return "" end
	local m = asegurarMision(datos)
	if m.reclamada then
		return "Mision diaria completada. Vuelve manana"
	end
	return string.format(
		"Mision diaria: entregas %d/5, anillos %d/1, pesca %d/2, cofres %d/1"
		.. " -> reclama 150 en el pad verde",
		math.min(m.entregas, 5), math.min(m.anillos, 1),
		math.min(m.pesca, 2), math.min(m.cofres, 1))
end

local function progresoMision(jugador, campo, cantidad)
	local datos = datosJugador[jugador]
	if not datos then return end
	local m = asegurarMision(datos)
	m[campo] = (m[campo] or 0) + (cantidad or 1)
	jugador:SetAttribute("Mision", textoMision(jugador))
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
	jugador:SetAttribute("Mision", textoMision(jugador))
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
				cristal.Size = Vector3.new(3.3, 5.0, 3.3)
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
		mision = datos.mision,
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
			if type(registro.mision) == "table" then datos.mision = registro.mision end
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
		progresoMision(jugador, "entregas", cantidad)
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

-- Actividades v0.4: carrera de anillos, pesca, tiro al blanco, cofres,
-- trampolines y mision diaria. Toda recompensa la decide el servidor con
-- distancia, tiempos y enfriamientos validados aqui.
local actividades = raiz:WaitForChild("Actividades")

local function pagar(jugador, monedas, motivo)
	local stats = jugador:FindFirstChild("leaderstats")
	if stats and monedas > 0 then
		stats.Monedas.Value += monedas
		print(jugador.Name .. " gano " .. monedas .. " monedas: " .. motivo)
	end
	actualizarHud(jugador)
end

local function cercaDe(jugador, parte, distancia)
	local personaje = jugador.Character
	local raizPersonaje = personaje and personaje:FindFirstChild("HumanoidRootPart")
	return raizPersonaje
		and (raizPersonaje.Position - parte.Position).Magnitude <= distancia
end

-- Carrera de anillos: pisa el pad, pasa los 8 anillos en orden y cobra
-- segun tu tiempo. El servidor lleva el orden y el cronometro.
local carrera = {}
local padCarrera = actividades:WaitForChild("PadCarrera")
letrero(padCarrera, "CARRERA DE ANILLOS: pisa para empezar", 6)
padCarrera.Touched:Connect(function(hit)
	local jugador = jugadorDe(hit)
	if not jugador or carrera[jugador] then return end
	if not cercaDe(jugador, padCarrera, 12) then return end
	carrera[jugador] = { siguiente = 1, inicio = os.clock() }
	jugador:SetAttribute("Evento", "Carrera: pasa el anillo 1 de 8")
	print(jugador.Name .. " empezo la carrera de anillos")
end)
for i = 1, 8 do
	local anillo = actividades:WaitForChild("Anillo" .. i)
	anillo.CanTouch = true
	anillo.Touched:Connect(function(hit)
		local jugador = jugadorDe(hit)
		local estado = jugador and carrera[jugador]
		if not estado or estado.siguiente ~= i then return end
		if not cercaDe(jugador, anillo, 14) then return end
		if i < 8 then
			estado.siguiente = i + 1
			jugador:SetAttribute("Evento",
				"Carrera: anillo " .. i .. " de 8, sigue al " .. (i + 1))
		else
			local tiempo = os.clock() - estado.inicio
			carrera[jugador] = nil
			local premio = math.clamp(math.floor(220 - tiempo * 2), 40, 200)
			jugador:SetAttribute("Evento", "")
			pagar(jugador, premio,
				"carrera de anillos en " .. string.format("%.1f", tiempo) .. "s")
			progresoMision(jugador, "anillos")
		end
	end)
end

-- Pesca de cristales: pisa el pad para lanzar, espera el aviso y pisa otra
-- vez a tiempo para atrapar. El servidor decide el momento y el premio.
local pesca = {}
local padPesca = actividades:WaitForChild("PadPesca")
letrero(padPesca, "PESCA DE CRISTALES: pisa para lanzar", 6)
padPesca.Touched:Connect(function(hit)
	local jugador = jugadorDe(hit)
	if not jugador or not cercaDe(jugador, padPesca, 12) then return end
	local ahora = os.clock()
	local estado = pesca[jugador]
	if not estado then
		pesca[jugador] = { listo = ahora + math.random(3, 7), vence = 0 }
		jugador:SetAttribute("Evento", "Pesca: esperando... no te muevas del pad")
		task.delay(pesca[jugador].listo - ahora, function()
			if pesca[jugador] and pesca[jugador].vence == 0 then
				pesca[jugador].vence = os.clock() + 2.5
				jugador:SetAttribute("Evento", "Pesca: AHORA pisa el pad otra vez")
			end
		end)
	elseif estado.vence > 0 then
		pesca[jugador] = nil
		jugador:SetAttribute("Evento", "")
		if ahora <= estado.vence then
			pagar(jugador, math.random(18, 45), "pesca de cristales")
			progresoMision(jugador, "pesca")
		else
			print(jugador.Name .. " perdio el cristal de pesca")
		end
	end
end)

-- Tiro al blanco de luz: clic en las dianas, con enfriamiento por jugador.
local ultimoTiro = {}
for i = 1, 5 do
	local diana = actividades:WaitForChild("Diana" .. i)
	local clic = Instance.new("ClickDetector")
	clic.MaxActivationDistance = 90
	clic.Parent = diana
	letrero(diana, "DIANA: haz clic", 6)
	clic.MouseClick:Connect(function(jugador)
		local ahora = os.clock()
		if ultimoTiro[jugador] and ahora - ultimoTiro[jugador] < 4 then return end
		if not cercaDe(jugador, diana, 95) then return end
		ultimoTiro[jugador] = ahora
		pagar(jugador, 12, "tiro al blanco de luz")
	end)
end

-- Cofres escondidos: 25 monedas, una vez por jugador y sesion.
local cofresAbiertos = {}
for _, cofre in ipairs(actividades:GetChildren()) do
	if cofre:IsA("BasePart") and cofre.Name == "Cofre" then
		cofre.Touched:Connect(function(hit)
			local jugador = jugadorDe(hit)
			if not jugador or not cercaDe(jugador, cofre, 12) then return end
			cofresAbiertos[jugador] = cofresAbiertos[jugador] or {}
			if cofresAbiertos[jugador][cofre] then return end
			cofresAbiertos[jugador][cofre] = true
			pagar(jugador, 25, "cofre escondido")
			progresoMision(jugador, "cofres")
		end)
	end
end

-- Trampolines: impulso vertical decidido por el servidor.
for _, trampolin in ipairs(actividades:GetChildren()) do
	if trampolin:IsA("BasePart") and trampolin.Name == "Trampolin" then
		local ultimoSalto = {}
		trampolin.Touched:Connect(function(hit)
			local jugador = jugadorDe(hit)
			if not jugador then return end
			local ahora = os.clock()
			if ultimoSalto[jugador] and ahora - ultimoSalto[jugador] < 1 then
				return
			end
			ultimoSalto[jugador] = ahora
			local raizPersonaje = jugador.Character
				and jugador.Character:FindFirstChild("HumanoidRootPart")
			if raizPersonaje then
				local v = raizPersonaje.AssemblyLinearVelocity
				raizPersonaje.AssemblyLinearVelocity =
					Vector3.new(v.X, 82, v.Z)
			end
		end)
	end
end

-- Mision diaria: reclamar 150 en el pad verde si esta completa.
local padMision = actividades:WaitForChild("PadMision")
letrero(padMision, "MISION DIARIA: reclama aqui", 6)
padMision.Touched:Connect(function(hit)
	local jugador = jugadorDe(hit)
	local datos = jugador and datosJugador[jugador]
	if not datos or not cercaDe(jugador, padMision, 12) then return end
	local m = asegurarMision(datos)
	if m.reclamada then return end
	if m.entregas >= 5 and m.anillos >= 1 and m.pesca >= 2 and m.cofres >= 1 then
		m.reclamada = true
		pagar(jugador, 150, "mision diaria")
		jugador:SetAttribute("Mision", textoMision(jugador))
		guardarJugador(jugador)
	else
		jugador:SetAttribute("Mision", textoMision(jugador))
	end
end)


print("Isla Prisma v0.4 listo: mundo gigante y actividades")
