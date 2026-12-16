# folio-storage

A plugin for Files (`folio`), Omarchy's file manager: a Storage section in the sidebar, one row per disk. A ring icon and a bar of nine steps, both as full as the disk. The row is only for looking at; the figures are in the details column.

![The Storage row at 20, 50 and 90 percent: the ring and the bar fill together](docs/levels.png)

Where it sits in the sidebar:

![The Files sidebar with the Storage section under Views](docs/sidebar.png)

## Install

```
git clone https://github.com/remigius-labs/folio-storage
mkdir -p ~/.local/share/folio/plugins
cp -r folio-storage/plugin/storage ~/.local/share/folio/plugins/
```

Then restart Files. The bar uses the progress-bar glyphs of a Nerd Font.

## Test

```
./test/run.sh
```

## License

MIT
