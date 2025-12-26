{-# LANGUAGE ExistentialQuantification #-}
module Main where
import Graphics.Gloss
import Graphics.Gloss.Interface.IO.Display
-- import Graphics.UI.GLUT.Begin
import Dibujo
import Interp
import qualified Basica.Ejemplo as E
import qualified Basica.Escher as Es
import qualified Graphics.Gloss.Data.Point.Arithmetic as V
import System.IO (hFlush, stdout)
import System.Console.ANSI


data AnyConf = forall a. AnyConf (Conf a)
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
--           Funciones para rellenar el fondo de la imagen inicial
-- comprender esta función es un buen ejericio.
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
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- Encapsulación de la configuración para interpretar el dibujo a hacer
data Conf a = Conf {
    basic :: a -> ImagenFlotante
  , fig  :: Dibujo a
  , width :: Float
  , height :: Float
  , r :: Picture -> Picture  -- Reposicionar figura
  }
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
--                          Configuraciones predefinidas
-----------------------------------------------------------------------------------
ej ancho alto = Conf {
                basic = E.interpBas
              , fig = E.ejemplo
              , width = ancho
              , height = alto
              , r = id
              }
-----------------------------------------------------------------------------------
escher ancho alto = Conf {
                basic = Es.interpBas
              , fig = Es.escher 4 Es.FishHD
              , width = ancho
              , height = alto
              , r = id
              }
-----------------------------------------------------------------------------------
moverCentro :: Float -> Float -> Picture -> Picture
moverCentro ancho alto = translate (-ancho / 2) (-alto / 2)

ejCentro ancho alto = Conf {
                basic = E.interpBas
              , fig = E.ejemplo
              , width = ancho
              , height = alto
              , r = moverCentro ancho alto
              }
-----------------------------------------------------------------------------------
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- Dada una computación que construye una configuración, mostramos por
-- pantalla la figura de la misma de acuerdo a la interpretación para
-- las figuras básicas. Permitimos una computación para poder leer
-- archivos, tomar argumentos, etc.
-- Una acción IO, se ejecuta y produce una CONFIGURACIÓN 
inicial :: AnyConf -> IO ()
inicial (AnyConf cfg) =               -- Con >>= se extrae la config de cfg
    let ancho  = (width cfg, 0)           -- Define vector de ancho
        alto  = (0, height cfg)           -- Define vector de alto
        -- Interpreta la basica (con basic del config) y la convierte a una imagen
        -- flotante, luego el dibujo es la estructura con transformaciones
        -- el origen (0,0), el vector horizontal y vertical
        imagen = interp (basic cfg) (fig cfg) (0, 0) ancho alto
    -- Aplica el grid en el fondo:
    -- muestra con win (condiguración de ventana) en blanco, la imagen (cuadrícula)
    in display win white . withGrid $ imagen
  where grillaGris = color grey $ grilla 10 (0, 0) 100 10
        withGrid p = pictures [p, grillaGris]
        grey = makeColorI 120 120 120 120
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- Configuración de la ventana:
-- Título de la ventana ( Ancho, Alto ) ( Posición incial )
win = InWindow "Paradigmas 2025 - Lab1" (500, 500) (0, 0)
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- Opciones de configuración: acá se mapean las configuraciones
opciones :: [(String, AnyConf)]
opciones =
  [ ("0", AnyConf (ej 100 100))                               -- Dibujo de ejemplo
  , ("1", AnyConf (escher 100 100))                           -- Escher versión 1
  , ("2", AnyConf (ejCentro 100 100))
  ]
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- Función principal que se ejecuta al iniciar el programa
-- Llama a la función inicial y con una configuración predefinida
main = do
  clearScreen            -- Limpia la consola
  setCursorPosition 0 0  -- Coloca el cursor en la posición superior izquierda
  ---------------------------------------------------------------------------------
  --                       Header de presentación
  ---------------------------------------------------------------------------------
  setSGR [SetColor Foreground Vivid Blue]
  putStrLn "                 Paradigmas de la Programación                     "
  setSGR [Reset]
  setSGR [SetColor Foreground Vivid Yellow]
  putStrLn "-------------------------------------------------------------------"
  setSGR [Reset]
  setSGR [SetConsoleIntensity BoldIntensity]
  putStrLn "Laboratorio 01: Un lenguaje que vale más que mil dibujos"
  putStrLn "Alumnos: Amor Salvador, Meza Nahuel, Testa Victoria y Villar Pedro"
  setSGR [Reset]
  setSGR [SetColor Foreground Vivid Yellow]
  putStrLn "-------------------------------------------------------------------"
  setSGR [Reset]
  -- Opciones de dibujo ------------------------------------------------------------
  setSGR [SetColor Foreground Vivid Green]
  putStrLn "Gráficos disponibles: "
  setSGR [Reset]
  putStrLn " --> 0) Dibujo de Ejemplo"
  putStrLn " --> 1) Escher versión actualizada"
  putStrLn " --> 2) ..."
  setSGR [Reset]
  ---------------------------------------------------------------------------------
  --                            Selección de la opción
  ---------------------------------------------------------------------------------
  putStr "Insertar opción: "
  hFlush stdout 
  opcion <- getLine
  case lookup opcion opciones of 
    Just conf -> inicial conf  -- Si la opción es válida, ejecuta la configuración
    Nothing   -> putStrLn "Opción inválida."  -- Si no, muestra un mensaje de error
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
