module Dibujo where

-- Definicion  del lenguaje
data Dibujo a = Basica a
              | Resize Int (Dibujo a)
              | Rotar (Dibujo a)
              | Apilar Int Int (Dibujo a) (Dibujo a)
              | Encimar (Dibujo a) (Dibujo a)
              deriving(Show, Eq)


-- Funcion Map (de Basicas) para nuestro sub-lenguaje.
mapDib :: (a -> b) -> Dibujo a -> Dibujo b
mapDib f (Basica x) = Basica (f x)
mapDib f (Resize a d) = Resize a (mapDib f d)
mapDib f (Rotar d1) = Rotar (mapDib f d1)
mapDib f (Apilar n m d1 d2) = Apilar n m (mapDib f d1) (mapDib f d2)
mapDib f (Encimar d1 d2) = Encimar (mapDib f d1) (mapDib f d2)



-- Funcion Fold para nuestro sub-lenguaje.
foldDib :: (a -> b) -> (Int -> b -> b) -> (b -> b) ->
       (Int -> Int -> b -> b -> b) -> 
       (b -> b -> b) ->
       Dibujo a -> b

foldDib sB sRes sR sA sEn d =
    let foldDibRecursiva = foldDib sB sRes sR sA sEn
    in case d of
        Basica x -> sB x
        Resize a d -> sRes a (foldDibRecursiva d)
        Rotar d -> sR $ foldDibRecursiva d
        Apilar m n d1 d2 -> sA m n (foldDibRecursiva d1) (foldDibRecursiva d2)
        Encimar d1 d2 -> sEn (foldDibRecursiva d1) (foldDibRecursiva d2)



--COMPLETAR (EJERCICIO 1-a)
toBool:: Dibujo (Int,Int) -> Dibujo Bool
toBool (Basica (x,y)) = Basica ((mod x y == 0) || (mod y x == 0))
toBool (Resize a d) = Resize a (toBool d)
toBool (Rotar d) = Rotar (toBool d)
toBool (Apilar a b d1 d2) = Apilar a b (toBool d1) (toBool d2)
toBool (Encimar d1 d2) = Encimar (toBool d1) (toBool d2) 


--COMPLETAR (EJERCICIO 1-b)
toBool2:: Dibujo (Int,Int) -> Dibujo Bool
toBool2 = mapDib (\(x,y) -> mod x y == 0 || mod y x == 0)

--COMPLETAR (EJERCICIO 1-c)
profundidad:: Dibujo a -> Int
profundidad (Basica a) = 1
profundidad (Resize a d) = 1 + (profundidad d)
profundidad (Rotar d) = 1 + (profundidad d)
profundidad (Apilar a b d1 d2) = 1 + (max (profundidad d1) (profundidad d2))
profundidad (Encimar d1 d2) = 1 + (max (profundidad d1) (profundidad d2))


--COMPLETAR (EJERCICIO 1-d)
profundidad2:: Dibujo a -> Int
profundidad2 = foldDib  (\x  -> 1) (\a d -> 1 + d) (\d -> 1 + d) (\a b d1 d2 -> 1 + max d1 d2) (\d1 d2 -> 1 + max d1 d2) 