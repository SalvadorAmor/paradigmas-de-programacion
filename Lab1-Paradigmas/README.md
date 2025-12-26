
# Laboratorio 01 : Un lenguaje que vale mas que mil dibujos.

<p align="center">
  <img src="https://img.shields.io/badge/Haskell-5e5086?style=for-the-badge&logo=haskell&logoColor=white" alt="Haskell"/>
  <img src="https://img.shields.io/badge/mac%20os-000000?style=for-the-badge&logo=macos&logoColor=F0F0F0" alt="macOS"/>
  <img src="https://img.shields.io/badge/Windows%2011-%230079d5.svg?style=for-the-badge&logo=Windows%2011&logoColor=white" alt="Windows 11"/>
  <img src="https://img.shields.io/badge/Ubuntu-E95420?style=for-the-badge&logo=ubuntu&logoColor=white" alt="Ubuntu"/>
</p>

---

#### Participantes:

- **Amor Salvador** 
- **Meza Nahuel**
- **Testa Victoria**
- **Villar Pedro**

#### Mejoras propuestas:

- **Agregar una CLI para el laboratorio**: se propone crear una interfaz de Línea de Comando para facilitar la interacción con el Laboratorio. Esto permitirá a los usuarios mostrar las distintas gráficas sin necesidad de abrir el archivo y modificar el código. Se encuentra implementada en el archivo `main.hs`.
- **Agregar un README**: se propone agregar un archivo README para documentar el laboratorio y su funcionamiento. Además de incluir las dependencias necesarias para su funcionamiento. 
- **Permitir dibujar con colores**: se propone agregar la posibilidad de dibujar con colores. Esto permitirá a los usuarios personalizar sus dibujos y hacerlos más atractivos visualmente. 
- **Ciertas mejoras estéticas en la pantall principal**: se buscó mejorar la estética de la ventana donde renderizamos nuestros dibujos. Todo dentro del mismo archivo `main.hs`.

#### Nueva dependencia

Para agregar la nueva dependencia, se debe agregar descargar la siguiente librería:

```bash
cabal install ansi-terminal
```

<details>
  <summary><small><strong>FUNCIONAMIENTO DE LA CLI</strong></small></summary>

  Al implementar esta mejora había dos cuestiones a tener en cuenta:

  - Poder seleccionar entre configuraciones predefinidas.
  - Evitar la necesidad de modificar la funcion `inicial` para cada dibujo.

Para solucionar la primera cuestión, se implementó un mapeo simplemente donde cada configuración va a corresponder a un dibujo distinto, luego cada opción va a hacer referencia a una de esas configuraciones.

Luego para poder "encapsular" los distintos tipos de dato que le deberiamos indicar a la función `inicial`, se habilitó la extensión de Haskell para cuantificadores existenciales, de esta manera podemos definir un tipo de dato que contenga todas las configuraciones posibles. 

```haskell
{-# LANGUAGE ExistentialQuantification #-}
data AnyConf = forall a. AnyConf (Conf a)
```

Y con esto ya nos ahorramos esa parte, ahora bien, para que cada configuración corresponda a un dibujo y ahorrarnos un chequeo cada vez que se haga uso de esta estructura, se definen *opciones* de la siguiente manera:

```haskell
opciones :: [(String, AnyConf)]
opciones = [ ("0", AnyConf (ej 100 100)) ]
```

Donde el primer elemento de la tupla es el nombre de la opción y el segundo es el tipo de dato que contiene la configuración. 

Por último simplemente mostramos por pantalla las distintas opciones y leemos si la opción que ingresa el usuario coincide con alguna de las opciones disponibles. Si coincide, se ejecuta la función `inicial` con la configuración correspondiente.

> Para mas estética, se agrega la dependencia `ansi-colors` para poder mostrar los colores en la CLI.

</details>

<details>
  <summary><small><strong>CÓMO AGREGAR DIBUJOS</strong></small></summary>

  1 - Definir el archivo donde se va a agregar el dibujo, respetando nuestro lenguaje, es decir, definiendo una básica, una interpretación de dicha básica y una función que concrete el dibujo. Sumado de cualquier otro tipo de función que realice transformaciones sobre la misma.

  2 - Definir dentro de `main.hs` la configuración de dicho dibujo. Importamos el módulo, y dentro definimos el tamaño, la figura, y la interpretación de la figura. 

  3 - Definir la opción dentro de `opciones` para que el usuario pueda elegirla.

  4 - Por último, agregar la opción a la cadena de prints que se le muestra al usuario para que pueda elegirla.

</details>
