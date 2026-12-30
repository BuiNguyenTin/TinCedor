# <img src="docs/icon.png" alt="" width="44" align="center"> TinCedor

Turn source code into an image for a slide, a blog post, or a README. TinCedor runs natively on Macs with Apple silicon. Edit directly in the preview, choose a theme, and copy a PNG without leaving the app. All processing happens on your Mac.

**[Download TinCedor 1.3.2 (.dmg)](https://github.com/BuiNguyenTin/TinCedor/releases/download/v1.3.2/TinCedor-1.3.2-arm64.dmg)** · Apple silicon only (arm64) · macOS 14 Sonoma or later

[Install](#install) · [Build from source](#build) · [Create a snippet](#snippet) · [Keyboard shortcuts](#keys) · [Tests](#tests) · [Source guide](#source)

![TinCedor showing a Swift function and the controls for syntax colors, background, typography and frame](docs/editor.png)

*Edit the code in the center. The inspector on the right controls the exported image. The zoom buttons at the bottom only change the preview.*

<a id="install"></a>
## Install on macOS

Open **Apple menu → About This Mac** to confirm your Mac uses Apple silicon and runs macOS 14 or later.

1. Download **[TinCedor-1.3.2-arm64.dmg](https://github.com/BuiNguyenTin/TinCedor/releases/download/v1.3.2/TinCedor-1.3.2-arm64.dmg)**. You do not need Xcode. If upgrading, save your work and quit TinCedor first.
2. Double-click the DMG in **Downloads**. In the window that opens, drag **TinCedor.app** onto **Applications**. Choose **Replace** if you are updating an older copy.
3. Wait for the copy to finish. In Finder, eject **TinCedor**, then open **Applications → TinCedor**.

**First launch.** This build has a local ad hoc signature and has not been notarized by Apple. If macOS cannot verify the developer, review [Apple’s guidance](https://support.apple.com/guide/mac-help/mh40616/mac). Only if you trust this download, go to **System Settings → Privacy & Security** after the first launch attempt and choose **Open Anyway** for TinCedor. If macOS reports malware or a damaged file, stop and check the download.

<details>
<summary>Verify the download with SHA-256</summary>

Run this in Terminal and compare the result with the checksum in the [v1.3.2 release notes](https://github.com/BuiNguyenTin/TinCedor/releases/tag/v1.3.2). If the values differ, discard the file.

```sh
shasum -a 256 ~/Downloads/TinCedor-1.3.2-arm64.dmg
```

</details>

<a id="build"></a>
## Build from source

Build on an **Apple silicon Mac**. Both the app and the tests target `arm64` and macOS 14 or later. Install the Xcode Command Line Tools or Xcode for the Swift compiler and macOS SDK. For Apple Shortcuts metadata, the build script looks for Xcode at `/Applications/Xcode.app`.

```sh
git clone https://github.com/BuiNguyenTin/TinCedor.git
cd TinCedor

# Build for this Mac and apply a local signature
./build.command

# Launch the app
open .build/TinCedor.app
```

To keep the app in Applications, run `open .build` and drag **TinCedor.app** to Applications in Finder. The build is signed locally (ad hoc) and has not been notarized by Apple.

To create the installer, run [`./package-dmg.command`](package-dmg.command). It checks that the app contains only `arm64` code, verifies the local signature and disk image, and prints the SHA-256 checksum. The output is `.build/TinCedor-1.3.2-arm64.dmg`.

**Upgrading from TinCode** — Save any work in the old app before closing it. Open **TinCedor.app** with the bright turquoise icon. On first launch, TinCedor imports your saved appearance. If you pinned the previous app to the Dock, replace its shortcut with TinCedor.

If you downloaded the source as a ZIP, extract it and open Terminal in the folder containing `build.command`. Skip the first two commands. If the scripts lack execute permissions, run `chmod +x build.command test.command package-dmg.command`.

<a id="snippet"></a>
## Create your first snippet

1. Click **Paste Code** to replace the example, open a UTF-8 file with the folder icon, or drop a file on the preview.
2. Open the language menu at the top left. Use **Detect Language** or pick one of 192 syntax grammars. For HTML, choose **HTML / XML**.
3. Pick a **Syntax Theme** from 20 base palettes and 100 variants. Switch to **Custom** to edit the colors of keywords, strings, comments, and other tokens.
4. In **Background**, choose a preset, a solid color, a gradient, transparency, or **Choose Image**. For a photo, adjust **Blur** and **Darken**.
5. Select **Copy Image** for a PNG, or use the arrow next to **Export** to pick a file type and scale.

### Preview controls

Pinch with two fingers over the preview to zoom between 5% and 400%. The **−** and **+** buttons move in steps of ten percentage points. Click the percentage to return to 100% or use **Fit**. This changes only your view. To change the exported text size, use the controls under **Typography**.

The sidebar button beside **Copy Image** hides the inspector. Open **More Settings** to adjust line highlights, window controls, filename visibility and shadow.

![Sample PNG with a Swift greeting in the Midnight theme on a Sunset background](docs/example.png)

*The example uses Midnight, Sunset and a width of 860 px. At 2× the exported image is 1,720 px wide. To run this Swift snippet in a separate file, add `import Foundation` for Calendar and Date.*

### Highlight lines in a tutorial

If your excerpt starts at line 40 of a longer file, turn on **Line numbers**, open **More Settings**, and set the first number to `40`. Enter `41, 43-45` to highlight those four lines. Wrapped lines keep their original numbering. Edit the filename at the top to change the caption without renaming the source file.

### Choose an export format

For PNG and JPEG, **Resolution** shows the pixel dimensions at the selected scale (1× to 4×). For JPEG, use **Quality** to adjust compression from 40% to 100%.

| Format | Best for | Details |
| --- | --- | --- |
| PNG | Slides and documentation | Lossless image, optional transparency, 1× to 4× |
| JPEG | Smaller images | Adjustable quality, transparent areas become white |
| PDF | Handouts and code review | Selectable text, custom page size, automatic breaks between visual lines |
| HTML | Selectable code on a page | Inline CSS, simplified background, no embedded personal photos |
| RTF | Word, Pages or Keynote | Editable syntax colors, background support varies by app |

<a id="keys"></a>
## Keyboard shortcuts

| Keys | Action |
| --- | --- |
| `⌘N` / `⌘O` | New snippet / open file |
| `⌘V` / `⇧⌘V` | Paste at the cursor / replace all code and detect its language |
| `⌘S` | Save a copy of the source code |
| `⇧⌘C` | Copy a PNG |
| `⇧⌘R` / `⇧⌘H` | Copy rich text / HTML |
| `⌘E` | Export with the current settings |
| `⇧⌘E` | Export a PDF without changing the current format |
| `⌘−` / `⌘=` | Zoom out / in |
| `⌘1` | Actual size |
| `⌥⌘I` | Show or hide the inspector |
| `⌘M` | Minimize the window |
| `⌘0` | Fit the preview to the window |

### Apple Shortcuts

Launch a build with Shortcuts metadata, then look for **Create Code Image** in Shortcuts. Try **Get Clipboard → Create Code Image → Save File**. The action accepts source text, an optional language such as `swift`, `js`, `python` or `sql`, and an optional filename. It returns a PNG.

## Privacy and limits

- The app loads syntax rules only when needed. Zoom and frame effects reuse the existing text layout. Photo previews use smaller buffers than high-resolution exports.
- TinCedor processes code locally and never executes your snippets. It remembers appearance settings. Press `⌘S` to save your code. Personal background photos stay in the current session.
- Each snippet can contain up to 60,000 UTF-16 code units and 2,000 lines. PNG and JPEG exports are limited to 48 megapixels, 24,000 pixels wide and 32,000 pixels high. Reduce the scale or split the snippet if needed.

<a id="tests"></a>
## Tests

```sh
# Rebuild the app and run the test suite
./test.command

# Inspect the interface at two sizes and the sample exports
open .build/check
```

Tests cover PDF text selection and pagination, repeated zoom steps, pinch calculations, frame layout reuse, loading the grammars, distinct themes, PNG and JPEG dimensions at every scale, transparency, photo blur, line wrapping, HTML escaping and an RTF round trip with Vietnamese text and emoji. The Shortcuts test covers PNG generation. Running a full workflow in Shortcuts requires a separate manual check.

<a id="source"></a>
## Source guide

| File | Responsibility |
| --- | --- |
| [main.swift](Sources/main.swift) | Window setup, menus and keyboard shortcuts |
| [Interface.swift](Sources/Interface.swift), [Controls.swift](Sources/Controls.swift) | Toolbar, inspector, language and export controls |
| [Studio.swift](Sources/Studio.swift), [Canvas.swift](Sources/Canvas.swift) | Document state, clipboard and live editing |
| [Syntax.swift](Sources/Syntax.swift) | Highlight.js in JavaScriptCore and token colors |
| [Style.swift](Sources/Style.swift), [Artwork.swift](Sources/Artwork.swift), [Photo.swift](Sources/Photo.swift) | Themes, vector backgrounds and photo processing |
| [Render.swift](Sources/Render.swift) | Text layout and PNG, JPEG, PDF, HTML and RTF exports |
| [Shortcuts.swift](Sources/Shortcuts.swift) | Apple Shortcuts action |
| [Tools/Pack.swift](Tools/Pack.swift) | Compress and index grammar modules for on-demand loading |
| [Tools/Icon.swift](Tools/Icon.swift) | App icon and ICNS generation |
| [Tests/main.swift](Tests/main.swift) | Automated checks |

The [in-app guide](Resources/Help.txt) is also available from **Help → TinCedor Help**.

## Third-party software

TinCedor bundles [Highlight.js](https://github.com/highlightjs/highlight.js) 11.11.1 for offline highlighting. The [bundled script](Resources/highlight.min.js) comes from [Highlightr](https://github.com/raspu/Highlightr/blob/master/src/assets/highlighter/highlight.min.js), Git blob `cca4de28fb36660e235d193dfee000932d342db4`. See the [Highlight.js BSD 3-Clause license](Resources/LICENSE-highlight.txt).
