<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

How it works
El chip transmite el mensaje "ITA UPA" de forma continua. Un divisor de reloj 
genera una "unidad" de tiempo de Morse (unos 200 ms con reloj de 1 MHz) y un 
contador de 60 posiciones recorre el mensaje. En cada posición:- El punto decimal del display (uo[7]) se enciende o apaga siguiendo el 
código Morse (punto = 1 unidad, raya = 3, espacio entre letras = 3, entre 
palabras = 7).- El display de 7 segmentos muestra la letra que se está transmitiendo: 
I, t, A, U, P, A.- LED_ITA (uio[0]) se enciende durante "ITA" y LED_UPA (uio[1]) 
durante "UPA".

How to test
Conecta un display de 7 segmentos a uo[6:0] (a a g) y un LED al punto
decimal uo[7].
Mantén ui[0] (TURBO) en 0. Con 1 la secuencia va 50,000 veces más rápido
y solo sirve para simulación.
Aplica reset y reloj de 1 MHz.
Observa las letras ITA UPA en el display, el Morse en el punto decimal y
los LEDs alternando entre ITA y UPA.

External hardware
Un display de 7 segmentos y dos LEDs opcionales en uio[0] y uio[1]. El 
demo board de Tiny Tapeout ya trae el display.
