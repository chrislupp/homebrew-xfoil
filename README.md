# homebrew-xfoil

Homebrew tap for [XFOIL](https://github.com/chrislupp/xfoil-applesilicon), patched for macOS ARM64 (Apple Silicon). Based on the original [XFOIL](https://web.mit.edu/drela/Public/web/xfoil/) by Mark Drela and Harold Youngren.

## Installation

```bash
brew tap chrislupp/xfoil
brew install xfoil
```

An X11 server (e.g. [XQuartz](https://www.xquartz.org)) is required at runtime for GUI and plotting:

```bash
brew install --cask xquartz
```
