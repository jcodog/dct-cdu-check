# Mantener y empaquetar CDU Check

[English](../releases.md) · [Deutsch](../de/releases.md) · [Français](../fr/releases.md) · **Español** · [Svenska](../sv/releases.md) · [Suomi](../fi/releases.md) · [Deutsch (Schweiz)](../de-CH/releases.md) · [Afrikaans](../af/releases.md)

Desde la raíz del repositorio, ejecuta `(cd CduCheck && lua ../tests/systems.lua)` para probar las líneas de suministro. Usa también los datos de prueba del panel, la vista general y los ajustes según los cambios. Crea un ZIP local con `python tools/pack.py --test-release-mode`. El empaquetador desactiva el modo de pruebas de desarrollo en el ZIP sin modificar el código fuente.

Los pushes a `main` que no omitan CI y las ejecuciones manuales del flujo pueden publicar una versión preliminar experimental. El flujo iguala las versiones de la etiqueta, el ZIP y el manifiesto, incrementa el número de parche cuando corresponde y firma en GitHub el commit de versión. Deja la primera línea de `RELEASE_NOTES.md` como descripción sencilla para quienes usan el lanzador. Distribuye solo el código Lua y el manifiesto. Los valores iniciales deben funcionar sin `config.json`. Un commit que solo modifica documentación puede usar `[skip ci]` para evitar que se generen una versión y un ZIP.

[Reglas para contribuir al catálogo](https://github.com/MajinBarx/DCT-Mods/blob/main/CONTRIBUTING.md)
