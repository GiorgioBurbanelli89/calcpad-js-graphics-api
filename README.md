# Calcpad JS Graphics API

A small **JavaScript graphics API for [Calcpad](https://calcpad.eu)** (by Nedelcho Ganchovski).
Calcpad renders the HTML/JS you place in a comment line, so you can load your own `.js`
and draw far richer, **interactive** graphics than the built-in plots — including a **real
WebGL 3D viewer you orbit with the mouse** — all driven by clean `#def` macros, so the
`.cpd` never contains any raw HTML.

## What's here

| File | What it is |
|---|---|
| `hekatan-3d.js` | **WebGL 3D** engine (`window.Hk3D`): perspective, mouse-orbit, colored quad faces (jet_r), lines, axis box, colorbar. |
| `hekatan-plot.js` | **2D canvas** engine (`window.HkPlot`): patches, lines, quiver, scatter, text, colorbar. |
| `glplot.js` / `mlplot.js` | Lower-level raw engines (`GL3` / `ML`). |
| `hekatan-math.js`, `mathsym.js` | Clean LaTeX-style inline math rendering. |
| `hekatan-slider.js`, `riemann_slider.js` | Interactive sliders. |
| `hekatan-plot.cpd` | The `#def` macro layer (MATLAB-like names) the `.cpd` calls: `figure$`, `figure3$`, `fill3$`, `line3$`, `render3$`, `colorbar3$`, … |
| `Test_III_Cook_didactico.cpd` | Example: **Cook's membrane** FEM (deflection **23.1657**, matches MATLAB & Python), drawn as a 3D deformed mesh you can orbit. |
| `API.md` | Full API reference + Calcpad gotchas. |
| `setup.bat` | Copies the `.js` into `%APPDATA%\Calcpad` (run once). |

## How it works

Calcpad (WPF) maps a virtual host **`calcpad.local` → its DocPath (`%APPDATA%\Calcpad`)**.
A macro like `figure3$` expands to:

```
'<script src="https://calcpad.local/hekatan-3d.js"></script><script>Hk3D.figure3("fig", 560, 470);</script>
```

The `.js` creates the `<canvas>` (WebGL + a 2D overlay for text) and the colorbar. Because the
`src` is fixed, the `.js` lives in one place and **any** `.cpd`, in any folder, finds it.

## Use it

1. **Install the API** — run `setup.bat` (copies the `.js` to `%APPDATA%\Calcpad`), or copy them there by hand.
2. **Open** `Test_III_Cook_didactico.cpd` in Calcpad and press **F5**.
3. At the bottom you get the **3D deformed mesh** (jet_r + undeformed grey + supports + axis box + colorbar) — **drag with the mouse to orbit**.

Your own `.cpd` only needs `#include hekatan-plot.cpd`, then compute, then call the macros.
Outside Calcpad (browser/CLI) use a relative `src="hekatan-3d.js"` with the `.js` next to the `.cpd`.

## Credit

Built on **Calcpad** by Nedelcho Ganchovski (Proektsoft). This is just a graphics layer that
rides on Calcpad's existing HTML/JS rendering — no fork, no patch.
