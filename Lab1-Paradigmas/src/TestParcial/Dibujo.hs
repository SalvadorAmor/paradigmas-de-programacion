module Dibujo where

-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
--                             Definición del lenguaje
data Dibujo a = Basica a 
              | Rotar (Dibujo a) 
              | Rotar45 (Dibujo a)  
              | Espejar (Dibujo a) 
              | Apilar Float Float (Dibujo a) (Dibujo a) 
              | Juntar Float Float (Dibujo a) (Dibujo a)
              | Encimar (Dibujo a) (Dibujo a)
              deriving (Eq, Show)
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
--  ->  Composición n-veces de una función con sí misma.
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
comp :: (a -> a) -> Int -> a -> a
comp f 0 x =  x
comp f n x = f (comp f (n-1) x)
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
--  -> Rotaciones de múltiplos de 90.
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
r180 :: Dibujo a -> Dibujo a
r180 = comp Rotar 2 
r270 :: Dibujo a -> Dibujo a
r270 = comp Rotar 3 
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
--  -> Pone una figura sobre la otra, ambas ocupan el mismo espacio.
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
(.-.) :: Dibujo a -> Dibujo a -> Dibujo a
(.-.) = Apilar 1 1
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
--  -> Pone una figura al lado de la otra, ambas ocupan el mismo espacio.
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
(///) :: Dibujo a -> Dibujo a -> Dibujo a
(///) = Juntar 1 1
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
--  -> Superpone una figura con otra.
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
(^^^) :: Dibujo a -> Dibujo a -> Dibujo a
(^^^) = Encimar 
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
--  -> Dadas cuatro dibujos las ubica en los cuatro cuadrantes.
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
cuarteto :: Dibujo a -> Dibujo a -> Dibujo a -> Dibujo a -> Dibujo a
cuarteto a b c d = (.-.) ((///) a b) ((///) c d)
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
--  -> Una dibujo repetido con las cuatro rotaciones, superpuestas.
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
encimar4 :: Dibujo a -> Dibujo a
encimar4 d1 = foldr1 (^^^) [d1, Rotar d1, r180 d1, r270 d1]
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
--  -> Cuadrado con la misma figura rotada i * 90, para i ∈ {0, ..., 3}.
--     No confundir con encimar4!
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
ciclar :: Dibujo a -> Dibujo a
ciclar d1 = cuarteto d1 (Rotar d1) (r180 d1) (r270 d1)
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
--  -> Transfomar un valor de tipo a como una Basica.
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
pureDib :: a -> Dibujo a
pureDib = Basica
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
--  -> Map para nuestro lenguaje.
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
mapDib :: (a -> b) -> Dibujo a -> Dibujo b
mapDib d (Basica a) = Basica (d a)
mapDib d (Rotar a) = Rotar (mapDib d a)
mapDib d (Espejar a) = Espejar (mapDib d a)
mapDib d (Rotar45 a) = Rotar45 (mapDib d a)
mapDib d (Apilar p1 p2 a b) = Apilar p1 p2 (mapDib d a) (mapDib d b)
mapDib d (Juntar p1 p2 a b) = Juntar p1 p2 (mapDib d a) (mapDib d b)
mapDib d (Encimar a b) = Encimar (mapDib d a) (mapDib d b)
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
--  -> Funcion de fold para Dibujos a 
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
foldDib :: (a -> b) -> 
       (b -> b) -> 
       (b -> b) -> 
       (b -> b) ->
       (Float -> Float -> b -> b -> b) -> 
       (Float -> Float -> b -> b -> b) -> 
       (b -> b -> b) ->
       Dibujo a -> 
       b
foldDib fbas frot fesp frot45 fapi fjun fenc dib = case dib of
    Basica x -> fbas x
    Rotar d -> frot (rec d)
    Espejar d -> fesp (rec d)
    Rotar45 d -> frot45 (rec d)
    Apilar x y d1 d2 -> fapi x y (rec d1) (rec d2)
    Juntar x y d1 d2 -> fjun x y (rec d1) (rec d2)
    Encimar d1 d2 -> fenc (rec d1) (rec d2)
  where
    rec = foldDib fbas frot fesp frot45 fapi fjun fenc