module Main where

import Dibujo ( Dibujo(Basica, Apilar, Espejar, Rotar, Rotar45, Juntar, Encimar) )
import Pred ( Pred, cambiar, anyDib, allDib, esRot360, esFlip2,
              errorRotacion, errorFlip, checkSuperfluo, Superfluo(..) )

-- Función auxiliar para imprimir el nombre del test, el valor esperado y el obtenido.
imprimeTest :: Show a => String -> a -> a -> IO ()
imprimeTest label expected obtained = do
  putStrLn $ label ++ ":\n  Expected: " ++ show expected ++ "\n  Obtained: " ++ show obtained ++ "\n"

--------------------------------------------------------------------------------
-- Dibujo de ejemplo
--------------------------------------------------------------------------------
dibujoTri :: Dibujo String
dibujoTri = Basica "Triangulo"

dibujoCua :: Dibujo String
dibujoCua = Basica "Cuadrado"

-- Dibujo compuesto: apila un Triangulo y un Cuadrado.
dibujoComp :: Dibujo String
dibujoComp = Apilar 1 1 dibujoTri dibujoCua

-- Dibujo con 4 rotaciones consecutivas.
dibujoRot360 :: Dibujo String
dibujoRot360 = Rotar (Rotar (Rotar (Rotar (Basica "Figura"))))

-- Dibujo con 2 espejados consecutivos.
dibujoFlip2 :: Dibujo String
dibujoFlip2 = Espejar (Espejar (Basica "Figura"))

--------------------------------------------------------------------------------
-- Tests para cambiar
--------------------------------------------------------------------------------
testCambiar :: IO ()
testCambiar = do
  putStrLn "======================== Testing 'cambiar' ========================"
  -- Test 1: Cambiar "Triangulo" en dibujoComp.
  let dibujoC1    = dibujoComp
      expectedC1  = Apilar 1 1 (Rotar (Basica "Triangulo")) (Basica "Cuadrado")
      resultC1    = cambiar (== "Triangulo") (\_ -> Rotar (Basica "Triangulo")) dibujoC1
  imprimeTest "cambiar Test 1 (cambiar 'Triangulo')" expectedC1 resultC1

  -- Test 2: Predicate que nunca se cumple: se espera que el dibujo no cambie.
  let expectedC2  = dibujoComp
      resultC2    = cambiar (== "NoExiste") (\_ -> Rotar (Basica "Triangulo")) dibujoComp
  imprimeTest "cambiar Test 2 (no se cumple el predicado)" expectedC2 resultC2

  -- Test 3: Cambiar en dibujo anidado: Espejar dibujoTri.
  let nestedCambiar = Espejar dibujoTri
      expectedC3    = Espejar (Rotar (Basica "Triangulo"))
      resultC3      = cambiar (== "Triangulo") (\_ -> Rotar (Basica "Triangulo")) nestedCambiar
  imprimeTest "cambiar Test 3 (anidado)" expectedC3 resultC3

--------------------------------------------------------------------------------
-- Tests para anyDib
--------------------------------------------------------------------------------
testAnyDib :: IO ()
testAnyDib = do
  putStrLn "============================ Testing 'anyDib' ============================"
  -- Test 1: dibujoComp contiene "Triangulo".
  let expectedA1 = True
      resultA1   = anyDib (== "Triangulo") dibujoComp
  imprimeTest "anyDib Test 1" expectedA1 resultA1

  -- Test 2: No existe "Circulo" en dibujoComp.
  let expectedA2 = False
      resultA2   = anyDib (== "Circulo") dibujoComp
  imprimeTest "anyDib Test 2" expectedA2 resultA2

  -- Test 3: Dibujo anidado con "Triangulo" en una rama.
  let nestedAny = Apilar 1 1 (Basica "Circulo") (Rotar (Basica "Triangulo"))
      expectedA3 = True
      resultA3   = anyDib (== "Triangulo") nestedAny
  imprimeTest "anyDib Test 3 (anidado)" expectedA3 resultA3

--------------------------------------------------------------------------------
-- Tests para allDib
--------------------------------------------------------------------------------
testAllDib :: IO ()
testAllDib = do
  putStrLn "============================ Testing 'allDib' ============================"
  -- Test 1: Dibujo donde todas las básicas son "Triangulo".
  let dibujoAll1 = Apilar 1 1 (Basica "Triangulo") (Basica "Triangulo")
      expectedAll1 = True
      resultAll1 = allDib (== "Triangulo") dibujoAll1
  imprimeTest "allDib Test 1 (todas 'Triangulo')" expectedAll1 resultAll1

  -- Test 2: dibujoComp (mezcla "Triangulo" y "Cuadrado") no cumple.
  let expectedAll2 = False
      resultAll2 = allDib (== "Triangulo") dibujoComp
  imprimeTest "allDib Test 2 (mezcla)" expectedAll2 resultAll2

  -- Test 3: Dibujo anidado con todas las básicas "Cuadrado".
  let dibujoAll3 = Espejar (Apilar 1 1 (Basica "Cuadrado") (Basica "Cuadrado"))
      expectedAll3 = True
      resultAll3 = allDib (== "Cuadrado") dibujoAll3
  imprimeTest "allDib Test 3 (anidado, todas 'Cuadrado')" expectedAll3 resultAll3

--------------------------------------------------------------------------------
-- Tests para esRot360
--------------------------------------------------------------------------------
testEsRot360 :: IO ()
testEsRot360 = do
  putStrLn "=========================== Testing 'esRot360' ==========================="
  -- Test 1: Dibujo con 4 rotaciones (dibujoRot360): se espera True.
  let expectedR1 = True
      resultR1   = esRot360 dibujoRot360
  imprimeTest "esRot360 Test 1 (4 rotaciones)" expectedR1 resultR1

  -- Test 2: Dibujo con 3 rotaciones: se espera False.
  let dibujoRot3 = Rotar (Rotar (Rotar (Basica "Figura")))
      expectedR2 = False
      resultR2   = esRot360 dibujoRot3
  imprimeTest "esRot360 Test 2 (3 rotaciones)" expectedR2 resultR2

  -- Test 3: Dibujo con 8 rotaciones: se espera True.
  let dibujoRot8 = Rotar (Rotar (Rotar (Rotar (Rotar (Rotar (Rotar (Rotar (Basica "Figura"))))))))
      expectedR3 = True
      resultR3   = esRot360 dibujoRot8
  imprimeTest "esRot360 Test 3 (8 rotaciones)" expectedR3 resultR3

--------------------------------------------------------------------------------
-- Tests para esFlip2
--------------------------------------------------------------------------------
testEsFlip2 :: IO ()
testEsFlip2 = do
  putStrLn "============================ Testing 'esFlip2' ==========================="
  -- Test 1: Dibujo con 2 flips (dibujoFlip2): se espera True.
  let expectedF1 = True
      resultF1   = esFlip2 dibujoFlip2
  imprimeTest "esFlip2 Test 1 (2 flips)" expectedF1 resultF1

  -- Test 2: Dibujo con 1 flip: se espera False.
  let dibujoFlip1 = Espejar (Basica "Figura")
      expectedF2  = False
      resultF2    = esFlip2 dibujoFlip1
  imprimeTest "esFlip2 Test 2 (1 flip)" expectedF2 resultF2

  -- Test 3: Dibujo con 3 flips: se espera True.
  let dibujoFlip3 = Espejar (Espejar (Espejar (Basica "Figura")))
      expectedF3  = True
      resultF3    = esFlip2 dibujoFlip3
  imprimeTest "esFlip2 Test 3 (3 flips)" expectedF3 resultF3

--------------------------------------------------------------------------------
-- Tests para errorRotacion
--------------------------------------------------------------------------------
testErrorRotacion :: IO ()
testErrorRotacion = do
  putStrLn "========================= Testing 'errorRotacion' ========================"
  -- Test 1: 4 rotaciones consecutivas (dibujoRot360): se espera [RotacionSuperflua].
  let expectedER1 = [RotacionSuperflua]
      resultER1   = errorRotacion dibujoRot360
  imprimeTest "errorRotacion Test 1 (4 rotaciones)" expectedER1 resultER1

  -- Test 2: 3 rotaciones: se espera [].
  let dibujoRot3 = Rotar (Rotar (Rotar (Basica "Figura")))
      expectedER2 = []
      resultER2   = errorRotacion dibujoRot3
  imprimeTest "errorRotacion Test 2 (3 rotaciones)" expectedER2 resultER2

  -- Test 3: 8 rotaciones: se espera [RotacionSuperflua, RotacionSuperflua].
  let dibujoRot8 = Rotar (Rotar (Rotar (Rotar (Rotar (Rotar (Rotar (Rotar (Basica "Figura"))))))))
      expectedER3 = [RotacionSuperflua, RotacionSuperflua]
      resultER3   = errorRotacion dibujoRot8
  imprimeTest "errorRotacion Test 3 (8 rotaciones)" expectedER3 resultER3

--------------------------------------------------------------------------------
-- Tests para errorFlip
--------------------------------------------------------------------------------
testErrorFlip :: IO ()
testErrorFlip = do
  putStrLn "=========================== Testing 'errorFlip' =========================="
  -- Test 1: 2 flips (dibujoFlip2): se espera [FlipSuperfluo].
  let expectedEF1 = [FlipSuperfluo]
      resultEF1   = errorFlip dibujoFlip2
  imprimeTest "errorFlip Test 1 (2 flips)" expectedEF1 resultEF1

  -- Test 2: 1 flip: se espera [].
  let dibujoFlip1 = Espejar (Basica "Figura")
      expectedEF2 = []
      resultEF2   = errorFlip dibujoFlip1
  imprimeTest "errorFlip Test 2 (1 flip)" expectedEF2 resultEF2

  -- Test 3: 4 flips: se espera [FlipSuperfluo, FlipSuperfluo].
  let dibujoFlip3 = Espejar(Espejar (Espejar (Espejar (Basica "Figura"))))
      expectedEF3 = [FlipSuperfluo, FlipSuperfluo]
      resultEF3   = errorFlip dibujoFlip3
  imprimeTest "errorFlip Test 3 (4 flips)" expectedEF3 resultEF3

--------------------------------------------------------------------------------
-- Tests para checkSuperfluo
--------------------------------------------------------------------------------
testCheckSuperfluo :: IO ()
testCheckSuperfluo = do
  putStrLn "======================== Testing 'checkSuperfluo' ========================"
  -- Test 1: Dibujo con error de rotación (dibujoRot360): se espera Left [RotacionSuperflua].
  let expectedCS1 = Left [RotacionSuperflua]
      resultCS1   = checkSuperfluo dibujoRot360
  imprimeTest "checkSuperfluo Test 1 (error rotación)" expectedCS1 resultCS1

  -- Test 2: Dibujo con error de flip (dibujoFlip2): se espera Left [FlipSuperfluo].
  let expectedCS2 = Left [FlipSuperfluo]
      resultCS2   = checkSuperfluo dibujoFlip2
  imprimeTest "checkSuperfluo Test 2 (error flip)" expectedCS2 resultCS2

  -- Test 3: Dibujo sin errores (dibujoComp): se espera Right dibujoComp.
  let expectedCS3 = Right dibujoComp
      resultCS3   = checkSuperfluo dibujoComp
  imprimeTest "checkSuperfluo Test 3 (sin error)" expectedCS3 resultCS3

--------------------------------------------------------------------------------
-- Main: Ejecuta todos los tests
--------------------------------------------------------------------------------
main :: IO ()
main = do
  testCambiar
  testAnyDib
  testAllDib
  testEsRot360
  testEsFlip2
  testErrorRotacion
  testErrorFlip
  testCheckSuperfluo
