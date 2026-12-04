# PaperScreen

Menu bar app that lays a paper texture over every display.

```sh
brew install santiagohervella/tap/paper-screen
```

The app turns on Launch at Login the first time it opens. Turn it off from the menu.

Each texture is rendered once into a static bitmap per display, so idle CPU is zero.

## Development

```sh
make install     # build, sign, copy into /Applications and start it
make stop        # stop the running copy
make uninstall   # remove the app
make textures    # rerender the PNG tiles from textures/source
make release VERSION=x.y  # build, sign, publish a GitHub release and update the Homebrew cask
```

The app is ad-hoc signed rather than notarized, so the Homebrew cask clears the quarantine flag after installing. A copy downloaded through a browser needs `xattr -dr com.apple.quarantine PaperScreen.app` before it opens.

## Textures

`textures/source` holds each texture's SVG filters. `textures/rendered` holds the PNG tiles the app ships, rasterized at 1x and 2x with headless Chrome by `scripts/render-textures.py`.

Background colors, blend modes, intensity ranges and defaults live in `Sources/PaperScreen/Texture.swift`.
