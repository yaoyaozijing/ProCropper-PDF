[中文](README.md) | [English](README.en.md) | [日本語](README.ja.md)

# ProCropper PDF

A cross-platform PDF cropper built with Flutter, designed to provide a smarter and more efficient PDF margin-cropping experience on both mobile and desktop. It runs as a standalone application and does not require any additional runtime environment.

This project is inspired by Briss's overlay preview and grouped cropping workflow, and further improves and refines that approach.
The system can automatically analyze page structure based on page content (text/ink distribution), split pages into different cropping groups, and generate matching crop areas, significantly reducing manual work for users.

# Features

- [x] PDF overlay preview
- [x] Multiple intelligent page grouping strategies
- [x] Automatic crop box generation
- [x] Manual crop box adjustment
- [x] Copy and paste crop boxes across multiple pages
- [x] Multiple crop boxes for a single group to support page-splitting workflows
- [x] Manual filtering of page edge areas
- [x] Aspect ratio locking for a full-screen experience across different screen sizes
- [x] Outward margin expansion mode
- [x] Share-based PDF import/export on mobile
- [x] Parameter-based and drag-and-drop import on desktop
- [x] Drag-and-drop PDF import on the home page
- [x] Responsive editor layout for both large and small screens
- [x] Multiple languages supported (Chinese, English, Japanese)
- [x] E-ink display optimization
- [x] Encrypted PDF processing
- [x] Preview cropped results
- [x] Fully automatic batch cropping
- [x] Precise per-page cropping
- [x] Command-line mode (Windows, Linux)
- [x] Performance optimization and improved large-file support

# Command-Line Mode

On desktop (Windows, Linux) the app can crop from the command line without a window, for scripts and batch jobs. It uses the same grouping and auto-crop pipeline as the GUI and does not interfere with a running GUI instance.

```
procropper_pdf_cli <input> [<input> ...] [options]      # Windows
procropper_pdf --cli <input> [<input> ...] [options]    # Linux (also works on Windows)
```

`<input>` is a PDF file or a folder of PDFs.

| Option | Description |
|---|---|
| `-o, --output <path>` | Output file (one PDF input only) or output folder. Default: `<name>_cropped.pdf` next to each source |
| `--per-page` | Precise per-page mode: detect every page on its own |
| `--level <level>` | Grouping level: `balanced` (default) or `strict` |
| `--no-odd-even` | Do not separate odd and even pages |
| `--exclude <pages>` | Pages to leave uncropped, e.g. `1-3,10` |
| `--edge-filter <l,t,r,b>` | Percentage of each page edge to ignore when detecting, e.g. `0,5,0,5` |
| `-r, --recursive` | Also process PDFs in subfolders (the folder structure is kept in the output) |
| `--password <pwd>` | Password for encrypted PDFs |
| `-f, --overwrite` | Replace existing output files (default: skip them) |
| `-h, --help` | Show help |

Exit codes: `0` success, `1` some files failed, `2` invalid arguments.

Examples:

```powershell
# Crop one file into D:\out\book.pdf
procropper_pdf_cli book.pdf -o D:\out\book.pdf

# Precise per-page mode
procropper_pdf_cli scan.pdf --per-page

# A whole folder, recursively, strict grouping, into another folder
procropper_pdf_cli D:\papers -r --level strict -o D:\papers_cropped
```

Notes:

- On Windows, use `procropper_pdf_cli.exe` next to the main executable: shells wait for it and get its exit code. `procropper_pdf.exe --cli` also works, but the shell does not wait for it to finish.
- On Linux a graphical session (X11 or Wayland) is required.
- The macOS app runs in the App Sandbox and cannot access arbitrary paths, so command-line mode is not available there; mobile platforms have no command-line mode.
- The first line on stderr may be a Flutter engine log (Impeller); it can be ignored.

# Supported Platforms

- [x] Windows
- [x] macOS
- [x] Android
- [x] iOS
- [x] Linux (experimental)

# Screenshots

### Standard Mode (Tablet, Desktop)
![Standard Mode](assets/snapshots/snapshot.png)

### Compact Mode (Phone)
![Compact Mode](assets/snapshots/snapshot_compact.png)
