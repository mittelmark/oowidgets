# oowidgets — Packages, Classes, Mixins & Applications

## Packages

| Package | Version | Path | Description |
|---------|---------|------|-------------|
| `oowidgets` | 0.6.0 | `oowidgets/oowidgets.tcl` | Core megawidget framework — `BaseWidget` + `widget` factory proc |
| `tkoo` | 0.6.0 | `oowidgets/tkoo.tcl` | TclOO wrappers for all standard Tk/ttk widgets (22 classes) |
| `paul` | 0.6.0 | `paul/paul.tcl` | Megawidget library — composite widgets, mixins, application base |
| `inifile` | 0.3.3 | `inifile/ini.tcl` | INI file parser (vendored from tcllib) |
| `lisi` | 0.0.3 | `lisi/lisi.tcl` | Graphics editor application |
| `tmedit` | 0.0.1 | `tmedit/tmedit.tcl` | TM / R Markdown code editor |
| `PNG` | 1.0 | `paul/png.tcl` | Pure-Tcl PNG writer |

---

## Package Dependency Graph

```
Tk 8.6+
  |
  +-- oowidgets 0.6.0
  |     |
  |     +-- tkoo 0.6.0
  |           |
  |           +-- paul 0.6.0
  |                 |
  |                 +-- lisi 0.0.3
  |                 |     +-- inifile 0.3.3
  |                 |
  |                 +-- tmedit 0.0.1
  |                       +-- inifile 0.3.3
  |
  +-- PNG 1.0          (standalone, no oowidgets dependency)
```

---

## Core Framework (`oowidgets`)

### `oowidgets::BaseWidget`
- **File:** `oowidgets/oowidgets.tcl`
- **Role:** Base class for every oowidgets widget
- **Key methods:**
  - `install tkWidgetType path ?opts?` — wraps a real Tk widget, renames the widget command, stores options
  - `configure ?-opt value ...?` — merges standard Tk options with custom widget options
  - `cget -option` — reads option values
  - `widget` — returns the underlying Tk widget path
  - `mixin ?-append? class ?args...?` — applies TclOO mixins at the object level
  - `unknown method ?args...?` — forwards unhandled calls to the wrapped widget

### `oowidgets::widget` (factory proc)
- **File:** `oowidgets/oowidgets.tcl`
- **Role:** Creates TclOO widget classes. Auto-injects `superclass oowidgets::BaseWidget`, creates a lowercase Tk command alias, and ensures the class name contains an uppercase letter.

### Helper Procs
- `::oo::Helpers::callback` / `::oo::Helpers::mymethod` — create method callbacks for Tcl < 8.7
- `::oo::Helpers::myvar` — returns a fully-qualified object variable name
- `::oo::define::onconfigure` / `::oo::define::oncget` — configure/cget hooks for custom options

---

## tkoo — Tk Widget Wrappers (`oowidgets/tkoo.tcl`)

All classes inherit from `oowidgets::BaseWidget`. Each wraps a single Tk/ttk widget.

| Class | Wraps | Key Additions |
|-------|-------|---------------|
| `tkoo::Button` | `ttk::button` | — |
| `tkoo::Canvas` | `tk::canvas` | — |
| `tkoo::CheckButton` | `ttk::checkbutton` | — |
| `tkoo::ComboBox` | `ttk::combobox` | — |
| `tkoo::Entry` | `ttk::entry` | — |
| `tkoo::Frame` | `ttk::frame` | — |
| `tkoo::Label` | `ttk::label` | — |
| `tkoo::LabelFrame` | `ttk::labelframe` | — |
| `tkoo::ListBox` | `tk::listbox` | — |
| `tkoo::Menu` | `tk::menu` | — |
| `tkoo::MenuButton` | `ttk::menubutton` | — |
| `tkoo::NoteBook` | `ttk::notebook` | — |
| `tkoo::PanedWindow` | `ttk::panedwindow` | — |
| `tkoo::ProgressBar` | `ttk::progressbar` | — |
| `tkoo::RadioButton` | `ttk::radiobutton` | — |
| `tkoo::Scale` | `ttk::scale` | — |
| `tkoo::ScrollBar` | `ttk::scrollbar` | — |
| `tkoo::Separator` | `ttk::separator` | — |
| `tkoo::SizeGrip` | `ttk::sizegrip` | — |
| `tkoo::SpinBox` | `ttk::spinbox` | — |
| `tkoo::Text` | `tk::text` | `peer create`, `mixinInit`, auto-propagates mixins to peers |
| `tkoo::TreeView` | `ttk::treeview` | — |

---

## paul — Megawidget Library (`paul/paul.tcl`)

### Widget Classes (inherit from `oowidgets::BaseWidget`)

| Class | File | Technique | Description |
|-------|------|-----------|-------------|
| `paul::Dlabel` | `paul/dlabel.tcl` | Inheritance | `ttk::label` that auto-adjusts font size to fit its text |
| `paul::Htext` | `paul/htext.tcl` | Composition | Hypertext help viewer (toolbar + `tk::text`) with back/forward/home navigation |
| `paul::ImEdit` | `paul/imedit.tcl` | Composition | Image editor composite — `paul::LabEntry` + `tk::text` + preview label |
| `paul::LabEntry` | `paul/labentry.tcl` | Composition | `ttk::label` + `ttk::entry` in a `ttk::frame` |
| `paul::notebook` | `paul/notebook.tcl` | Inheritance | `ttk::notebook` with extended tab management (relabel, reorder, close) |
| `paul::Rotext` | `paul/rotext.tcl` | Inheritance | Read-only `tk::text` widget |
| `paul::Splittext` | `paul/splittext.tcl` | Composition | `ttk::panedwindow` containing a `tkoo::Text` and its peer — split view (vertical/horizontal) via Ctrl-x 2/3/1 |
| `paul::Statusbar` | `paul/statusbar.tcl` | Composition | `ttk::label` + `ttk::progressbar` in a `ttk::frame` |

---

### Text Mixins (for `tkoo::Text` or `tk::text`)

Applied at the object level via `$widget mixin -append ::paul::tx<mixin>`.

| Mixin | File | Description |
|-------|------|-------------|
| `paul::txautorep` | `paul/txmixins.tcl` | Auto-replace abbreviations as you type (e.g., `(ar)` → `auto-replication`) |
| `paul::txblocksel` | `paul/txmixins.tcl` | Column/block selection via Ctrl+click+drag |
| `paul::txfileproc` | `paul/txmixins.tcl` | File operations — `fileNew`, `fileOpen`, `fileSave`, `fileSaveAs`, recent files menu |
| `paul::txhighlight` | `paul/txmixins.tcl` | Syntax highlighting with mode (tcl, md, sql, txt) and custom regex patterns via `addHighlights` |
| `paul::txindent` | `paul/txmixins.tcl` | Auto-indentation for code editing |
| `paul::txmatching` | `paul/txmixins.tcl` | Highlights matching parentheses, brackets, and braces |
| `paul::txpopup` | `paul/txmixins.tcl` | Right-click edit popup menu (cut, copy, paste, select all, undo, redo) |
| `paul::txtemplate` | `paul/txmixins.tcl` | Code template insertion (reads templates from `paul/templates/`) |
| `paul::txunicode` | `paul/txmixins.tcl` | Unicode character picker and insertion |

### Treeview Mixins (for `tkoo::TreeView` or `ttk::treeview`)

| Mixin | File | Description |
|-------|------|-------------|
| `paul::tvband` | `paul/tvmixins.tcl` | Alternating row colors (striped rows) |
| `paul::tvedit` | `paul/tvmixins.tcl` | In-place cell editing (single-click or F2) |
| `paul::tvfilebrowser` | `paul/tvmixins.tcl` | File system browser treeview (directory navigation) |
| `paul::tvoutliner` | `paul/tvmixins.tcl` | Document outline viewer (headings-based tree) |
| `paul::tvksearch` | `paul/tvmixins.tcl` | Keyboard incremental search within the treeview |
| `paul::tvsortable` | `paul/tvmixins.tcl` | Click column header to sort ascending/descending |
| `paul::tvtooltip` | `paul/tvmixins.tcl` | Hover tooltips for tree items |
| `paul::tvtree` | `paul/tvmixins.tcl` | Tree structure with icon/button support |

### Combobox Mixins (for `tkoo::ComboBox` or `ttk::combobox`)

| Mixin | File | Description |
|-------|------|-------------|
| `paul::cbfilter` | `paul/cbmixins.tcl` | Filter dropdown values as user types |
| `paul::cbhistory` | `paul/cbmixins.tcl` | History-aware combobox (up/down arrows recall previous entries) |

### Utility / App Framework Classes

| Class | File | Description |
|-------|------|-------------|
| `paul::basegui` | `paul/basegui.tcl` | Application base class — creates a styled toplevel with menu bar, status bar, autoscroll support, and `onexit` cleanup |
| `paul::history` | `paul/history.tcl` | Generic undo/redo stack — `add`, `undo`, `redo`, `clear`, navigation |
| `paul::Timer` | `paul/paul.tcl` | Simple elapsed-time timer — `start`, `stop`, `elapsed` |

---

## Applications

### lisi — Graphics Editor (`lisi/lisi.tcl`)
- **Package:** `lisi 0.0.3`
- **Run:** `tclsh lisi/lisi.tcl [file]`
- **Dependencies:** `paul`, `inifile`
- **Description:** Creates images by scripting external tools (Graphviz dot, PlantUML, ditaa, etc.). Features:
  - Uses `paul::basegui` for the application shell
  - Uses `tkoo::Text` as the main editor with `txfileproc`, `txpopup`, `txhighlight` mixins
  - INI file for recent files and settings persistence
  - Live preview and export to PNG/SVG

### tmedit — TM/R Markdown Editor (`tmedit/tmedit.tcl`)
- **Package:** `tmedit 0.0.1`
- **Run:** `tclsh tmedit/tmedit.tcl [file]`
- **Dependencies:** `paul`, `inifile`
- **Description:** Literate programming editor for TM (Tcl Markdown) and R Markdown documents. Features:
  - Uses `paul::basegui` for the application shell
  - Uses `paul::ImEdit` as the main editor widget
  - Applies `txfileproc`, `txpopup`, `txtemplate` mixins
  - Syntax highlighting, code folding, template insertion
  - Document preview via external tools

---

## Directory Layout

```
oowidgets/
  |-- oowidgets/           # Core: oowidgets 0.6.0 + tkoo 0.6.0
  |     |-- oowidgets.tcl
  |     |-- tkoo.tcl
  |     |-- pkgIndex.tcl
  |
  |-- paul/                # Megawidget library: paul 0.6.0
  |     |-- paul.tcl       (sources all sub-files)
  |     |-- basegui.tcl    (paul::basegui)
  |     |-- cbmixins.tcl   (combobox mixins)
  |     |-- dlabel.tcl     (paul::Dlabel)
  |     |-- history.tcl    (paul::history)
  |     |-- htext.tcl      (paul::Htext)
  |     |-- imedit.tcl     (paul::ImEdit)
  |     |-- labentry.tcl   (paul::LabEntry)
  |     |-- notebook.tcl   (paul::notebook)
  |     |-- rotext.tcl     (paul::Rotext)
  |     |-- splittext.tcl  (paul::Splittext)
  |     |-- statusbar.tcl  (paul::Statusbar)
  |     |-- tvmixins.tcl   (treeview mixins)
  |     |-- txmixins.tcl   (text mixins)
  |     |-- png.tcl        (PNG writer)
  |     |-- images.tcl     (embedded icons)
  |     |-- templates/     (template files for txtemplate)
  |     |-- pkgIndex.tcl
  |
  |-- inifile/             # Vendored: inifile 0.3.3
  |-- lisi/                # Application: lisi 0.0.3
  |-- tmedit/              # Application: tmedit 0.0.1
  |-- samples/             # Demo/example widgets
  |-- tests/               # tcltest test suite
  |-- docs/                # Generated documentation
```

---

## Architecture Patterns

1. **Inheritance** — Single Tk widget wrapped via `install` (e.g., `tkoo::Button`, `paul::Dlabel`, `paul::Rotext`). All class-level mixins applied via `oo::define`.

2. **Composition** — Multiple Tk widgets packed inside a `ttk::frame` (e.g., `paul::LabEntry`, `paul::Splittext`). Sub-widgets exposed via accessor methods.

3. **Object-level Mixins** — Functionality added to individual widget instances via `oo::objdefine` (e.g., `txhighlight` applied to a specific text widget). The `mixin` method on `BaseWidget` automates this pattern.

4. **Peer Propagation** — `tkoo::Text` tracks peer widgets and auto-propagates `mixin` and `mixinInit` calls so mixins (highlights, abbreviations, etc.) work identically across all views.

5. **Application Base** — `paul::basegui` provides a standard Tk application skeleton (styled toplevel, menu bar, status bar). Applications compose it rather than inherit from it.
