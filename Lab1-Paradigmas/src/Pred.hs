module Pred where

import Dibujo ( foldDib, Dibujo(..) )

type Pred a = a -> Bool

--Para la definiciones de la funciones de este modulo, no pueden utilizar
--pattern-matching, sino alto orden a traves de la funcion foldDib, mapDib 

-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- Dado un predicado sobre básicas, cambiar todas las que satisfacen
-- el predicado por el resultado de llamar a la función indicada por el
-- segundo argumento con dicha figura.
-- Por ejemplo, `cambiar (== Triangulo) (\x -> Rotar (Basica x))` rota
-- todos los triángulos.
cambiar :: Pred a -> (a -> Dibujo a) -> Dibujo a -> Dibujo a
cambiar p f = foldDib (\a -> if p a then f a else Basica a)
                      Rotar
                      Espejar
                      Rotar45
                      Apilar
                      Juntar
                      Encimar
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- Alguna básica satisface el predicado.
anyDib :: Pred a -> Dibujo a -> Bool
anyDib p = foldDib p id id id f f (||)
    where 
        f a b = (||) 
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- Todas las básicas satisfacen el predicado.
allDib :: Pred a -> Dibujo a -> Bool
allDib p = foldDib p id id id f f (&&)
    where 
        f a b = (&&) 
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- Hay 4 rotaciones seguidas. Rotar ( Rotar ( Rotar ( Rotar dibujo)))
-- Lo que salga de foldib, tomo el primer elemento con fst, el primer elemento
-- es el booleano que indica si se cumplió o no el predicado esRot360
esRot360 :: Pred (Dibujo a)
esRot360 = fst . foldDib bas frot fesp frot45 fapi fjun fenc
  where
    -- Para un nodo Basica, no hay rotación: no se encontró (False)
    -- y el contador se inicia en 0.
    bas _ = (False, 0)
    -- Para Rotar: se toma el resultado del sub-dibujo (flag, contador)
    -- y se incrementa el contador. Si al incrementar se alcanza 4 o más,
    -- se activa el flag indicando que se encontró una secuencia de 4.
    frot (flag, count) = (flag || (count + 1 >= 4), count + 1)
    -- Para Espejar y Rotar45, la secuencia de rotaciones se rompe;
    -- sigue el flag pero se resetea el contador a 0.
    fesp (flag, _)   = (flag, 0)
    frot45 (flag, _) = (flag, 0)
    -- Para constructores que combinan dos subdibujos (Apilar, Juntar, Encimar),
    -- se combinan los flags (con OR) y se resetea el contador, ya que la secuencia
    -- de rotaciones no se extiende.
    fapi _ _ (flag1, _) (flag2, _) = (flag1 || flag2, 0)
    fjun _ _ (flag1, _) (flag2, _) = (flag1 || flag2, 0)
    fenc (flag1, _) (flag2, _)     = (flag1 || flag2, 0)
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- Hay 2 espejados seguidos.
esFlip2 :: Pred (Dibujo a)
esFlip2 = fst . foldDib bas frot fesp frot45 fapi fjun fenc
  where
    -- En una básica, no hay espejeo: se retorna (False, 0)
    bas _ = (False, 0)
    -- Un Rotar o Rotar45 rompe la secuencia de espejeo, se resetea el contador.
    frot (flag, _) = (flag, 0)
    frot45 (flag, _) = (flag, 0)
    -- Para Espejar, se incrementa el contador; si al hacerlo alcanza o pasa 2, se marca True.
    fesp (flag, count) = (flag || (count + 1 >= 2), count + 1)
    -- Para combinadores, se combinan los flags y se reinicia el contador.
    fapi _ _ (flag1, _) (flag2, _) = (flag1 || flag2, 0)
    fjun _ _ (flag1, _) (flag2, _) = (flag1 || flag2, 0)
    fenc (flag1, _) (flag2, _)     = (flag1 || flag2, 0)
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛

data Superfluo = RotacionSuperflua | FlipSuperfluo
  deriving Show
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- Chequea si el dibujo tiene una rotacion superflua
-- Se usa para señalar que se han aplicado 4 rotaciones consecutivas 
errorRotacion :: Dibujo a -> [Superfluo]
errorRotacion = fst . foldDib bas frot fesp frot45 fapi fjun fenc
  where
    -- En una Basica no hay rotación
    bas _ = ([], 0)
    -- En Rotar, se incrementa el contador
    frot (errs, count) = (if (count + 1) `mod` 4 == 0 then errs ++ [RotacionSuperflua]
                            else errs, count + 1)
    -- Espejar y Rotar45 rompen la secuencia de rotaciones
    fesp (errs, _)   = (errs, 0)
    frot45 (errs, _) = (errs, 0)
    -- En los combinadores, combinamos los errores de ambas ramas y reseteamos el contador
    fapi _ _ (errs1, _) (errs2, _) = (errs1 ++ errs2, 0)
    fjun _ _ (errs1, _) (errs2, _) = (errs1 ++ errs2, 0)
    fenc (errs1, _) (errs2, _)     = (errs1 ++ errs2, 0)
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- Chequea si el dibujo tiene un flip superfluo
-- Indica que dos espejados consecutivos son redundantes ya que se cancelan mutuamente.
errorFlip :: Dibujo a -> [Superfluo]
errorFlip = fst . foldDib bas frot fesp frot45 fapi fjun fenc
  where
    bas _ = ([], 0)
    -- Rotar y Rotar45 rompen la secuencia de espejeo.
    frot (errs, _) = (errs, 0)
    frot45 (errs, _) = (errs, 0)
    -- Para Espejar, incrementamos el contador.
    fesp (errs, count) = (if (count + 1) `mod` 2 == 0 then errs ++ [FlipSuperfluo]
                            else errs, count + 1)
    -- En los combinadores, combinamos los errores de ambas ramas y reseteamos el contador
    fapi _ _ (errs1, _) (errs2, _) = (errs1 ++ errs2, 0)
    fjun _ _ (errs1, _) (errs2, _) = (errs1 ++ errs2, 0)
    fenc (errs1, _) (errs2, _)     = (errs1 ++ errs2, 0)
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- Aplica todos los chequeos y acumula todos los errores, y
-- sólo devuelve la figura si no hubo ningún error.
checkSuperfluo :: Dibujo a -> Either [Superfluo] (Dibujo a)
checkSuperfluo dib = 
    let errores = errorFlip dib ++ errorRotacion dib
    in if null errores
       then Right dib
       else Left errores
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛

