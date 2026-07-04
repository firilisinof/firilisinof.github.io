# firilisinof.github.io

Personal blog: Typst compiled to HTML (experimental HTML export), styled with [Tufte CSS](https://edwardtufte.github.io/tufte-css/).

## Build

```sh
nix run .#build
```

## Preview

```sh
nix run .#serve
```

## Deploy

Push to `main`. GitHub Actions builds the site with `nix build` and deploys it to GitHub Pages.
