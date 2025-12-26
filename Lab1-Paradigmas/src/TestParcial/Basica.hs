module Basica where
import Graphics.Gloss
import Graphics.Gloss.Data.Vector
import Graphics.Gloss.Data.Color
import Graphics.Gloss.Geometry.Angle
import qualified Graphics.Gloss.Data.Point.Arithmetic as V
import Dibujo
import Interp

data Basica = Circulo

-- el vector nulo
vCero :: Vector
vCero = (0,0)

interpbas :: Basica -> Picture
interpbas Circulo = Circle 2
