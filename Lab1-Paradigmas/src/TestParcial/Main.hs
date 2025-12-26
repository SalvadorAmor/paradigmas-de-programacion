module Main where
import Graphics.Gloss
import Graphics.Gloss.Interface.IO.Display
import Dibujo
import Interp
import qualified Graphics.Gloss.Data.Point.Arithmetic as V
import Graphics.Gloss.Data.Picture
import Basica as E

lineasH :: Vector -> Float -> Float -> [Picture]
lineasH origen@(x, y) longitud separacion = map (lineaH . (*separacion)) [0..]
  where lineaH h = line [(x, y + h), (x + longitud, y + h)]
-- Una grilla de n líneas, comenzando en origen con una separación de sep y
-- una longitud de l (usamos composición para no aplicar este
-- argumento)
grilla :: Int -> Vector -> Float -> Float -> Picture
grilla n origen sep l = pictures [ls, lsV]
  where ls = pictures $ take (n+1) $ lineasH origen sep l
        lsV = translate 0 (l*toEnum n) (rotate 90 ls)

data Conf a = Conf {
    basic :: a -> Picture               -- Transforma el valor básico
  , fig  :: Dibujo a                             -- Es el dibujo construido
  , width :: Float                               -- Tamaño del lienzo
  , height :: Float
  , r :: Picture -> Picture                      -- Reposicionar figura
  , title :: String                              -- Nuevo !!!!!!!!!!!!!
  }

ej ancho alto = Conf {
                basic = E.interpbas
              , fig = Circulo
              , width = ancho
              , height = alto
              , r = id
              , title = "XD"
              }


-- Dada una computación que construye una configuración, mostramos por
-- pantalla la figura de la misma de acuerdo a la interpretación para
-- las figuras básicas. Permitimos una computación para poder leer
-- archivos, tomar argumentos, etc.
-- Una acción IO, se ejecuta y produce una CONFIGURACIÓN 
inicial :: IO (Conf ej) -> IO ()
inicial cf = cf >>= \cfg ->                   -- Con >>= se extrae la config de cfg
    let ancho  = (width cfg, 0)               -- Define vector de ancho
        alto  = (0, height cfg)               -- Define vector de alto
        -- Interpreta la basica (con basic del config) y la convierte a una imagen
        -- flotante, luego el dibujo es la estructura con transformaciones
        -- el origen (0,0), el vector horizontal y vertical
        imagen = interp (basic cfg) (fig cfg) (0, 0) ancho alto
        -- Obtenemos el titulo y lo combinamos con la imagen
        titulo   = translate 0 (height cfg + 18) $ scale 0.1 0.1 $ text ("Figura: " ++ title cfg)
        imagenConTitulo = pictures [imagen, titulo]
    -- Aplica el grid en el fondo:
    -- muestra con win (condiguración de ventana) en blanco, la imagen (cuadrícula)
    in display win white . withGrid $ imagenConTitulo
  where grillaGris = color grey $ grilla 10 (0, 0) 100 10
        withGrid p = pictures [p, grillaGris]
        grey = makeColorI 120 120 120 120

-- Configuración de la ventana:
-- Título de la ventana ( Ancho, Alto ) ( Posición incial )
win = InWindow "Paradigmas 2025 - Lab1" (500, 500) (0, 0)
-- Llama a la función inicial y con una configuración predefinida
main = inicial $ return (ej 100 100)

