# API de gráficas para Calcpad — documentación completa (`mlplot.js`, `glplot.js`, `mlplot.cpd`)

> Para que **cualquier persona o IA** entienda cómo funcionan los `.js`, la capa `#def`, cómo
> se cargan, y cómo extenderlos. Las gráficas se dibujan **dentro de Calcpad** (canvas inline),
> nunca se exporta PNG.

---

## 1. Idea central (la arquitectura)

Calcpad es una calculadora: su lenguaje `.cpd` calcula matrices, resuelve sistemas, etc.
Pero **no sabe dibujar gráficas ricas**. La solución:

```
  .cpd  (solo calcula y LLAMA)  --->  #def (mlplot.cpd)  --->  ML.* / GL3.*  (motores .js)
```

- **Todo el HTML/canvas/WebGL crudo vive en los `.js`** (`mlplot.js` = 2D, `glplot.js` = 3D).
- **El `.cpd` NO tiene HTML crudo.** Solo incluye `mlplot.cpd` y llama macros con nombres
  tipo MATLAB (`figure$`, `patch$`, `fill3$`, `colorbar$`, …).
- Los `.js` **crean el `<canvas>`** ellos mismos (`document.createElement`), así que en el
  `.cpd` no hay ni una etiqueta `<canvas>`.

**Por qué importa:** Calcpad **parsea** el `.cpd` (y rompe con `<`, `>`, `#`, `"`, `'`, `""`…).
Pero **NO parsea los `.js`** (los carga como archivo) → dentro del `.js` se usa cualquier
JavaScript libremente. Esa separación es la clave de todo.

### Los 3 archivos

| Archivo | Qué es | Objeto JS |
|---|---|---|
| `mlplot.js` | Motor **2D** sobre `<canvas>` contexto `2d` | `window.ML` |
| `glplot.js` | Motor **3D** sobre `<canvas>` contexto `webgl` (GPU) + overlay 2D para texto | `window.GL3` |
| `mlplot.cpd` | Capa **`#def`** (nombres MATLAB) que SOLO llama a `ML.*` / `GL3.*` | — |

---

## 2. Cómo se cargan los `.js` (¡importante para que se vean!)

Calcpad (WPF) muestra el HTML con `NavigateToString`, cuya base de rutas NO es la carpeta del
`.cpd`. Por eso un `<script src="mlplot.js">` **relativo no carga**. Solución:

Calcpad mapea un **host virtual `calcpad.local` → su carpeta `DocPath`** (`%APPDATA%\Calcpad`).
Entonces `figure$`/`figure3$` cargan así:

```
<script src="https://calcpad.local/mlplot.js"></script>
```

**Requisito:** `mlplot.js` y `glplot.js` deben estar en **`%APPDATA%\Calcpad`**.
- En esta carpeta hay un **`setup.bat`** que los copia ahí (doble clic, una vez).
- Es un lugar FIJO: cualquier `.cpd`, en cualquier carpeta, los encuentra. Mueves el `.cpd`
  y sigue funcionando.

> En navegador/CLI (fuera de Calcpad) `calcpad.local` no resuelve; ahí se usaría `src="mlplot.js"`
> relativo con el `.js` en la misma carpeta.

---

## 3. Convención de ejes (ETABS/SAP)

**X = ancho · Z = altura · Y = normal al plano (sale del plano).**
GDL por nudo en los FEM: `u_x, u_z, θ_y` (el drilling θ_y gira sobre la normal Y).
En 3D una membrana plana va en `(x, 0, z)` (Y=0). En 2D el eje vertical es la altura.

---

## 4. Flujo de uso

### 2D
```
#include mlplot.cpd
... calcular nodos/desplazamientos ...
#val
figure$(fig; W; H)            ' crea el canvas 2D
axis$(x0; x1; y0; y1)         ' rango de datos -> pixeles (+ margenes para numeros)
grid$(ndx; ndy)               ' plano cartesiano: grilla + numeros + caja
patch$(x1;y1; ...; t)         ' celda coloreada jet_r (t en 0..1)   [una por elemento]
plot$ / line$ / quiver$ / fixed$ / moment$ ...
xlabel$(x ancho m)  ylabel$(z altura m)  title$(...)
colorbar$(vmin; vmax)         ' barra de color CON valores (sobre el canvas)
endfig$
#equ
```

### 3D (WebGL)
```
#include mlplot.cpd
... calcular ...
#val
figure3$(fig; W; H)                       ' crea canvas WebGL + overlay de texto
view3$(az; el)                            ' angulos de camara (grados)
axis3$(x0;x1; y0;y1; z0;z1)               ' caja de datos
cartesian3$(x0;x1; y0;y1; z0;z1; ndx; ndz)' plano cartesiano 3D (caja + numeros + etiquetas)
fill3$(x1;y1;z1; ...; x4;y4;z4; t1;t2;t3;t4) ' cara jet_r por vertice (gradiente suave)
line3$(x1;y1;z1; x2;y2;z2; col)           ' linea (malla sin deformar, apoyos, flecha)
tick3$(x;y;z; numero)  label3$(x;y;z; texto)  ' texto 3D suelto (sigue la rotacion)
datatip3$(|u|)                            ' activa el hover (datatip estilo MATLAB) con su etiqueta
#for j = 1 : n_j                          ' por nudo: registra su valor para el hover
	datapoint3$(dx_j.j; dz_j.j; um_j.j)
#loop
render3$                                  ' dibuja + activa orbitar(arrastrar) + zoom(rueda) + hover
endfig$
colorbar3$(vmin; vmax; alto)              ' barra de color HTML al lado del canvas
#equ
```

`color` siempre es el ÚLTIMO argumento y va **pelado**: `#cc0000`, `red`, `royalblue`.
`t` es un valor 0..1 que mapea al colormap **jet_r** (0 = rojo, 1 = azul).

---

## 5. Referencia de la API

### 5.1 — 2D (`figure$` ... `endfig$`)  →  `window.ML`

| `#def` | Función JS | Qué hace |
|---|---|---|
| `figure$(id; w; h)` | `ML.figure` | crea el `<canvas>` 2D, lo inserta donde está el `<script>` |
| `axis$(x0; x1; y0; y1)` | `ML.axis` | fija rango de datos + márgenes (`mL,mB,mR,mT`) + escala |
| `grid$(ndx; ndy)` | `ML.grid` | grilla + ticks + **números** en X/Y + caja (plano cartesiano) |
| `patch$(x1;y1;…;x4;y4; t)` | `ML.patch` | cuadrilátero relleno coloreado por `t` (jet_r) |
| `fill$(…; col)` | `ML.fill` | polígono relleno con color explícito |
| `plot$/line$(x1;y1;x2;y2; col)` | `ML.plot/line` | segmento |
| `quiver$(x;y; dx;dy; col)` | `ML.quiver` | flecha (vector) |
| `moment$(x;y; col)` | `ML.moment` | flecha curva de momento |
| `scatter$(x;y; col)` · `rectangle$(…)` | `ML.scatter/rectangle` | punto / rectángulo |
| `fixed$(x1; y; x2)` | `ML.fixed` | apoyo **empotrado** (línea + rayado de tierra) |
| `pinned$(x; y)` | `ML.pinned` | apoyo **articulado** (triángulo) |
| `text$(x;y; s; col)` · `title$(s)` · `xlabel$(s)` · `ylabel$(s)` | — | textos |
| `colorbar$(vmin; vmax)` | `ML.colorbar` | barra de color jet_r **con valores** (sobre el canvas) |
| `datatip$(etiqueta)` | `ML.datatip` | activa el **datatip hover** 2D (como `datacursormode`): muestra el valor del nudo bajo el cursor |
| `datapoint$(x; y; v)` | `ML.datapoint` | registra un nudo `(x, y)` y su valor `v` para el hover (uno por nudo, en un `#for`) |
| `endfig$` | — | cierra el `<script>` |

### 5.2 — 3D WebGL (`figure3$` ... `endfig$`)  →  `window.GL3`

| `#def` | Función JS | Qué hace |
|---|---|---|
| `figure3$(id; w; h)` | `GL3.figure3` | crea canvas **WebGL** + canvas **overlay 2D** (para texto) |
| `view3$(az; el)` | `GL3.view3` | ángulos de cámara (grados) |
| `axis3$(x0;x1; y0;y1; z0;z1)` | `GL3.axis3` | bbox de datos; resetea buffers y ticks; fija distancia de cámara |
| `cartesian3$(x0;x1;y0;y1;z0;z1; ndx; ndz)` | `GL3.cartesian3` | **plano cartesiano 3D**: caja + números X/Z + etiquetas, en 1 llamada |
| `fill3$(x1;y1;z1;…;x4;y4;z4; t1;t2;t3;t4)` | `GL3.fill3` | cara cuadrilátera coloreada jet_r **por vértice** (gradiente suave, como FaceColor=interp de MATLAB) |
| `line3$(x1;y1;z1; x2;y2;z2; col)` | `GL3.line3` | línea 3D (malla sin deformar, apoyos, flecha…) |
| `datatip3$(etiqueta)` | `GL3.datatip` | activa el **datatip hover** (como `datacursormode` de MATLAB): al pasar el cursor sobre el modelo se muestra el valor del nudo más cercano |
| `datapoint3$(x; z; v)` | `GL3.datapoint` | registra un nudo `(x, 0, z)` y su valor `v` para el hover (uno por nudo, en un `#for`) |
| `tick3$(x;y;z; valor)` | `GL3.tick3` | número 3D en el overlay (sigue la rotación) |
| `label3$(x;y;z; texto)` | `GL3.tick3` | etiqueta de texto 3D (misma función, texto en vez de número) |
| `render3$` | `GL3.render3` | compila shaders, sube buffers, dibuja, activa mouse (orbitar + zoom) |
| `colorbar3$(vmin; vmax; alto)` | `GL3.colorbar3` | crea un `<div>` HTML de barra de color con valores, al lado del canvas |
| `endfig$` | — | cierra el `<script>` |

### 5.3 — BOTONES paso a paso (stepper)  →  `window.ML`

Un widget interactivo de **tarjetas con botones ◀ Anterior / Siguiente ▶** para explicar
algo por pasos (didáctico, "explicar ETABS desde Calcpad"). NO usa canvas: crea su propio
`<div>` con cabecera, cuerpo y botones. Se navega con clic.

| `#def` | Función JS | Qué hace |
|---|---|---|
| `steps$(titulo)` | `ML.steps` | abre el widget (carga `mlplot.js` + `<script>`), con su título |
| `step$(titulo; texto)` | `ML.step` | agrega una tarjeta (título + cuerpo). Una por paso |
| `endsteps$` | `ML.endsteps` | cierra: muestra el paso 1 y cablea los botones |

**En el texto** de `step$`: `*negrita*` y `//` = salto de línea. **Evitar** `"`, `;`, `'`, `<`, `>`
(rompen el parser del `.cpd`); la matemática real va aparte con `#noc`. Ejemplo:

```
#include mlplot.cpd
#val
steps$(La idea en 3 pasos)
step$(1 - Lineal; *P = k·u*. El doble de carga da el doble de movimiento.)
step$(2 - No lineal; el material *fluye* y la rigidez CAE. // No es una recta.)
step$(3 - Como se resuelve; carga en INCREMENTOS + iterar (*Newton-Raphson*).)
endsteps$
#equ
```

Demo completo: `No_Lineal_Botones_didactico.cpd` (botones + `#noc` que sustituye los números).
Se abre en **Calcpad-Symbolic** (la app de `.cpd`; `#noc` no existe en Calcpad-Suite-Py, que
es `.py`-only). Tras actualizar `mlplot.js`, **reiniciar Calcpad** (WebView2 cachea el `.js`).

---

## 6. Cómo funcionan los `.js` por dentro

### 6.1 `mlplot.js` (objeto `ML`, contexto `2d`)
- `ML.figs` = mapa de figuras; `ML.cur` = id de la figura activa; `ML.S()` = estado activo.
- **`figure`**: `document.createElement("canvas")`, lo inserta en el DOM con
  `document.currentScript.parentNode.insertBefore(canvas, currentScript)` (queda donde está
  la llamada). Escala por `devicePixelRatio`. Guarda `ctx`, tamaño, márgenes, modo "2d".
- **`axis`**: guarda `xmin..ymax`; calcula `sc = min(anchoUtil/rangoX, altoUtil/rangoY)` usando
  los márgenes (`mL` izq para números Y, `mB` abajo para números X, `mR` der para colorbar).
- **`X(x)` / `Y(y)`**: mapean dato→píxel. `X = mL + (x-xmin)*sc`. `Y = h - mB - (y-ymin)*sc`
  (Y invertido porque en canvas el píxel crece hacia abajo).
- **`jet(t)`**: jet **invertido** (`u=1-t`; `c(z)=clamp(1.5-|4u-z|)`; rgb = `(c(3),c(2),c(1))`).
  t=0→rojo, t=1→azul.
- **`patch/fill/line/...`**: dibujan con `ctx.*` mapeando con `X`/`Y`.
- **`grid`**: dibuja líneas de grilla tenues + caja + números (`ctx.fillText`) en los bordes.
- **`colorbar`**: en modo 2D dibuja la barra + valores sobre el canvas; en modo 3D encola
  (no se usa en 3D, ahí va `colorbar3`).

### 6.2 `glplot.js` (objeto `GL3`, contexto `webgl` + overlay `2d`)
- **`figure3`**: crea un `<div>` contenedor `position:relative`, dentro un `<canvas>` WebGL y
  ENCIMA otro `<canvas>` 2D transparente (`position:absolute; pointer-events:none`) que se usa
  SOLO para el **texto** (el GPU no dibuja texto). Guarda `gl`, `octx` (overlay), buffers
  `verts`/`lverts`, lista `ticks`, ángulos `az/el`, bbox `bb`, distancia `dist`.
- **Geometría**: `fill3` mete 6 vértices (2 triángulos) por cara con color = `jet(t)*sombreado`
  (el sombreado es `|normal·luz|`, da relieve). `line3` mete 2 vértices por línea en `lverts`.
- **Texto 3D**: `tick3(x,y,z,texto)` guarda el texto y su posición 3D. En cada frame se PROYECTA
  esa posición a píxeles (`_proj2` usando la matriz `mvp` actual) y se dibuja en el overlay con
  `octx.fillText`. Por eso los números **siguen la rotación**.
- **Cámara / proyección**: `_persp` (perspectiva) y `_look` (mirar al centro de la bbox desde
  `eye` calculado con `az/el/dist`); `mvp = P*V`. Matrices column-major (`_mul`).
- **`render3`**: compila el vertex+fragment shader (`attribute pos, color; uniform mat4 mvp`),
  sube `verts` (triángulos) y `lverts` (líneas) a 2 buffers, dibuja, y engancha
  `onmousedown/move/up` (orbitar: cambia `az/el`) y `onwheel` (zoom: cambia `dist`),
  redibujando con `_draw`.
- **`_draw`**: limpia, calcula `mvp`, dibuja triángulos y líneas por GPU, y luego dibuja los
  `ticks` (texto) en el overlay 2D proyectando cada uno.
- **`colorbar3`**: crea un `<div>` con un degradado CSS jet_r + 5 valores; lo inserta al lado.
- `preserveDrawingBuffer:true` en el contexto (para que el frame persista / se pueda capturar).

---

## 7. Gotchas de Calcpad (lo que rompe el `.cpd`, NO el `.js`)

| Síntoma | Causa | Solución |
|---|---|---|
| `'` abre/cierra parser de texto/HTML (toggle) | `'a = 'x' b` → `a = ` + valor(x) + ` b` | NO poner comentarios `'…` DENTRO de un bloque `#val` (se meten en el `<script>` y rompen el JS) |
| `"…"` | inicia un **encabezado**; en `#def`, `"col$"` envuelve un string de JS | — |
| `&quot;` en el JS embebido | un **string vacío `""`** se escapa | evitar `"" + s` (usar `String()` o nada) |
| `Error parsing "e" as units` | notación científica `24.85e6` | usar decimal `24850000` |
| Todo el doc sale como texto | el símbolo **`π`** | usar GRADOS (Calcpad trig es en grados) o `4*atan(1)` |
| `#for` anidado en `#val` no se despliega | — | precalcular en `#hide`, un solo `#for` en `#val` |
| `#` en el `.cpd` | directiva | OK dentro del `.js` (Calcpad no lo parsea); en colores `#cc0000` como arg de macro SÍ funciona |

**Regla de oro:** todo lo "raro" de HTML/JS (`#`, `<`, `>`, `"`, `""`) va **dentro del `.js`**,
nunca crudo en el `.cpd`.

---

## 8. Cómo EXTENDER (agregar una primitiva nueva)

1. **En el `.js`** (`mlplot.js` o `glplot.js`): agrega un método al objeto `ML`/`GL3`, p.ej.
   `ML.circle = function(x, y, r, col){ var ctx=this.S().ctx; ... }`. Usa cualquier JS.
2. **En `mlplot.cpd`**: agrega el `#def` que solo lo LLAMA:
   `#def circle$(x$; y$; r$; col$) = 'ML.circle('x$', 'y$', 'r$', "col$");`
   (coords con `'x$'` = valor; color/texto con `"col$"` = string).
3. **En el `.cpd`** de uso: `circle$(3; 2; 0.5; #ff8800)` dentro de `#val…#equ`.
4. Copia el `.js` actualizado a `%APPDATA%\Calcpad` (o corre `setup.bat`).

---

## 9. Archivos de esta carpeta

| Archivo | Qué es |
|---|---|
| `mlplot.js` · `glplot.js` | los 2 motores (van a `%APPDATA%\Calcpad`) |
| `mlplot.cpd` | la capa `#def` (se incluye con `#include mlplot.cpd`) |
| `setup.bat` | copia los `.js` al `%APPDATA%\Calcpad` (correr 1 vez) |
| `Test_*.cpd` · `Muro_*.cpd` | ejemplos FEM (elemento membrana ITW-1990) validados |
| `comparar_itw_python.py` | cross-check numpy (Calcpad = MATLAB = Python) |
| `graficar_cook_3d_xz.m` | referencia MATLAB del gráfico 3D X-Z |
| `README.md` · `API.md` | documentación |

---

## 10. Funciones MATLAB agregadas (charts 2D/3D)

Todas son **elemento por elemento** (una llamada = un elemento): el `.cpd` recorre el
vector/matriz con `#for` y llama la macro por cada punto/celda. Color = último arg, pelado.

### Ejes para datos (no equal-aspect)
| `#def` | JS | Qué hace |
|---|---|---|
| `axischart$(x0;x1;y0;y1)` | `ML.axischart` | escala X/Y **independiente** (estira para llenar) — para charts de datos |
| `semilogx$ / semilogy$ / loglog$(x0;x1;y0;y1)` | `ML.axislog` | ejes **logarítmicos** (X, Y, o ambos) |

> `axis$` sigue siendo **equal-aspect** (geometría/FEM). Usa `axischart$` para `bar/plot/stem/…`.

### Charts 2D
| `#def` | JS | Qué hace |
|---|---|---|
| `bar$(x; y; w; col)` | `ML.bar` | una barra (0→y), centrada en x, ancho w |
| `stem$(x; y; col)` | `ML.stem` | tallo: línea 0→y + círculo |
| `area$(x1;y1; x2;y2; col)` | `ML.area` | relleno hasta y=0 (trapecio) + borde superior |
| `stairs$(x1;y1; x2;y2; col)` | `ML.stairs` | escalón (horizontal luego vertical) |
| `errorbar$(x; y; e; col)` | `ML.errorbar` | punto + barra vertical ±e con tapas |
| `marker$(x; y; tipo; col)` | `ML.marker` | marcador `o . * + x s d ^ v` (estilos de `plot`) |
| `imagesc$(x; y; w; h; t)` | `ML.imagesc` | una celda coloreada (imagesc/pcolor/heatmap), `t∈[0,1]` |
| `contour$(x0;y0; x1;y1; v00;v10;v11;v01; lv; col)` | `ML.contourCell` | iso-segmento de **1 celda** (marching squares); el `.cpd` recorre celdas × niveles |
| `polar$(θ; r; col)` | `ML.polar` | punto polar (θ en **grados**); usa `axis$` simétrico ±rmax |
| `legend$(x; y; etiqueta; col)` | `ML.legend` | una entrada de leyenda (swatch + texto) en coords de datos |
| `pie$(cx; cy; r; a0; a1; col)` | `ML.pie` | una porción de pastel (ángulos en grados, a0>a1 = horario); el `.cpd` recorre las rebanadas |
| `compass$(dx; dy; col)` | `ML.compass` | flecha desde el origen (0,0) — campo direccional/polar |

### Charts 3D (objeto `GL3`)
| `#def` | JS | Qué hace |
|---|---|---|
| `scatter3$(x; y; z; t)` | `GL3.point3` | marcador 3D (3 quads cruzados, visible desde cualquier ángulo), color por `t` |
| `quiver3$(x; y; z; dx; dy; dz; col)` | `GL3.quiver3` | vector 3D (tallo + cabeza de flecha) |
| `stem3$(x; y; z; t)` | `GL3.stem3` | tallo 3D vertical (z=0→z) + marcador |
| `trisurf$(x1;y1;z1; …; t1;t2;t3)` | `GL3.tri3` | cara **triangular** (trisurf/trimesh) |
| `sphere3$(cx; cy; cz; r; t)` | `GL3.sphere` | **esfera** completa (loops lat/long internos → `fill3`) |
| `cylinder3$(cx; cy; z0; z1; r; t)` | `GL3.cylinder` | **cilindro** (cara lateral) |

> `surf`/`mesh` = recorrer la malla con `fill3$` (1 quad por celda, 4 valores en las esquinas → degradado jet suave).
> `plot3` = recorrer con `line3$` (segmento a segmento).
> **Cámara 3D:** arrastrar = orbitar · rueda = zoom · **Shift+arrastrar o botón derecho = pan** (nuevo).

**Recuerda:** tras editar los `.js`, cópialos a `%APPDATA%\Calcpad` y **reinicia Calcpad** (WebView2 cachea el JS).
