import Control.Concurrent (threadDelay)
import System.IO
import Data.List (isPrefixOf)
import System.Process
--  Punto de entrada del programa
main :: IO ()
main = do
    putStrLn " Reproduciendo Cancion" -- Menasaje de inicio

    _ <- spawnCommand "cmd /c start cancion.mp3" -- Abre el mp3
    
    threadDelay 4300000 -- Tiempo de delay mientras esta cargando el mp3, en windows (tener reproductor multimedia de predeterminado de windows) a futuro se podria usar una funcion recursiva para comprobar constantemente si se esta reproduciendo, asi avanzar apenas inicie el mp3
    
    lineas <- leerLRC "cancion.lrc" -- Leemos el archivo LRC y lo convertimos en lista de líneas

    tocarCancion lineas -- Describe en la consola cada parrafo de la cancion
    
    return ()
    


-- --- Funciones de Ayuda ---

-- Dada una cadena, indica si es una linea de la cancion, en caso de no serla retorna falso.
esLineaDeLaCancion :: String -> Bool
esLineaDeLaCancion cadena = verificarEnPosicion 0 cadena

-- Recibe la posición a verificar formato mmssxx.
verificarEnPosicion :: Int -> String -> Bool
verificarEnPosicion 10 _ = True
verificarEnPosicion 0 (c:cs) | esCorcheteAbierto c = verificarEnPosicion 1 cs
verificarEnPosicion 1 (c:cs) | esDigito c          = verificarEnPosicion 2 cs
verificarEnPosicion 2 (c:cs) | esDigito c          = verificarEnPosicion 3 cs
verificarEnPosicion 3 (c:cs) | esDosPuntos c       = verificarEnPosicion 4 cs
verificarEnPosicion 4 (c:cs) | esDigito c          = verificarEnPosicion 5 cs
verificarEnPosicion 5 (c:cs) | esDigito c          = verificarEnPosicion 6 cs
verificarEnPosicion 6 (c:cs) | esPunto c           = verificarEnPosicion 7 cs
verificarEnPosicion 7 (c:cs) | esDigito c          = verificarEnPosicion 8 cs
verificarEnPosicion 8 (c:cs) | esDigito c          = verificarEnPosicion 9 cs
verificarEnPosicion 9 (c:cs) | esCorcheteCerrado c = verificarEnPosicion 10 cs
verificarEnPosicion _ _ = False

-- Indica si es un dígito del '0' al '9'.
esDigito :: Char -> Bool
esDigito c = c >= '0' && c <= '9'

-- Indica si es un corchete abierto.
esCorcheteAbierto :: Char -> Bool
esCorcheteAbierto c = c == '['

-- Indica si es un corchete Cerrado.
esCorcheteCerrado :: Char -> Bool
esCorcheteCerrado c = c == ']'

-- Indica si son dos puntos.
esDosPuntos :: Char -> Bool
esDosPuntos c = c == ':'

-- Indica si es un punto.
esPunto :: Char -> Bool
esPunto c = c == '.'


-- Dado un string extrae un double el tiempo en segundos de la línea de la canción.
parsearTiempo :: String -> Double
parsearTiempo linea = do
    let tiempoStr = take 8 (drop 1 linea) -- "00:18.12"
    let minutos = read (take 2 tiempoStr) :: Double
    let segundos = read (take 2 (drop 3 tiempoStr)) :: Double
    let centesimas = read (drop 6 tiempoStr) :: Double
    minutos * 60 + segundos + centesimas / 100


-- Dado un string elimina el tiempo de la línea y deja solo la letra.
sacarTiempo :: String -> String
sacarTiempo linea = do
    let (tiempo, resto) = span (/= ']') linea
    if not (null resto) && isPrefixOf "]" resto
        then tail resto
        else ""

-- Función que lee un archivo LRC y lo convierte en lista de strings
leerLRC :: FilePath -> IO [String]
leerLRC archivo = do
    contenido <- readFile archivo
    return (lineasRecursivo contenido)

-- Dado un string que separa un String en líneas
lineasRecursivo :: String -> [String]
lineasRecursivo "" = []
lineasRecursivo s  =
    let (linea, resto) = span (/= '\n') s
        resto' = if null resto then "" else tail resto
    in linea : lineasRecursivo resto'

-- Dada un cancion en formato lrc, describe linea por linea esperando los segundos indicados en el formato.
tocarCancion :: [String] -> IO ()
tocarCancion lineas = tocarConDelayRelativo lineas 0

-- Dada una linea describe en la consola el mensaje luego de esperar los segundos, milisegundos, indicados en el formato
tocarConDelayRelativo :: [String] -> Double -> IO ()
tocarConDelayRelativo [] _ = return ()
tocarConDelayRelativo (x:xs) tiempoAnterior =
    if esLineaDeLaCancion x
        then do
            let tiempoActual = parsearTiempo x
            let delaySegundos = tiempoActual - tiempoAnterior
            let delayMicrosegundos = round (delaySegundos * 1000000)
            threadDelay delayMicrosegundos
            putStrLn (sacarTiempo x)
            tocarConDelayRelativo xs tiempoActual
        else tocarConDelayRelativo xs tiempoAnterior








