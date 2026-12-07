# Typst plugin

[Typst](https://typst.app/) TOML plugin for [proto](https://moonrepo.dev/proto).

This plugin installs the official prebuilt Typst release archives from
[`typst/typst`](https://github.com/typst/typst/releases). It uses the
proto TOML plugin format v2 and requires proto 0.63.0 or newer.

## Installation

Add the following to `.prototools`:

```toml
[plugins.tools]
typst = "https://raw.githubusercontent.com/Hebilicious/proto-plugins/main/plugins/typst/typst.toml"

[tools.typst]
version = "0.15.1"
```

Or add it explicitly:

```shell
proto plugin add typst https://raw.githubusercontent.com/Hebilicious/proto-plugins/main/plugins/typst/typst.toml
```

## Usage

```shell
# install latest stable release
proto install typst

# install a specific version
proto install typst 0.15.1

# run Typst
proto run typst -- --version
proto run typst -- compile document.typ document.pdf
```

## Version Detection

The plugin checks `.typst-version`:

```text
0.15.1
stable
```

## Supported Platforms

- Linux x64, musl
- Linux arm64, musl
- macOS x64
- macOS arm64
- Windows x64
- Windows arm64

## Contributing

```shell
moon run typst:e2e
```
