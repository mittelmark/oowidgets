[![License](https://img.shields.io/badge/license-BSD3-lightgray.svg)](https://github.com/mittelmark/oowidgets/blob/main/LICENSE)
[![Release](https://img.shields.io/github/v/release/mittelmark/oowidgets.svg?label=current+release)](https://github.com/mittelmark/oowidgets/releases)
![Downloads](https://img.shields.io/github/downloads/mittelmark/oowidgets/total)
![Commits](https://img.shields.io/github/commits-since/mittelmark/oowidgets/latest)

# oowidgets

Package for creating megawidgets using TclOO (WIP).

**Files:**

- [oowidgets/oowidgets.tcl](oowidgets/oowidgets.tcl) - implementation
- [oowidgets/pkgIndex.tcl](oowidgets/pkgIndex.tcl) - the package file
- [samples/flash.tcl](samples/flash.tcl) - some sample code to create widgets

**Links:**

- [Tutorial](https://htmlpreview.github.io/?https://raw.githubusercontent.com/mittelmark/oowidgets/master/tutorial.html)
- [Manual](https://htmlpreview.github.io/?https://raw.githubusercontent.com/mittelmark/oowidgets/master/oowidgets/oowidgets.html)
- [Download](https://github.com/mittelmark/oowidgets/archive/refs/heads/main.zip)
- [Wiki](https://wiki.tcl-lang.org/page/oowidgets)

**Usage:**

```tcl
oowidgets::widget CLASSNAME CODE
```

This creates a command name where all letters are lowercase. The class name (CLASSNAME) must contain at least one uppercase letter so it can be distinguished from a regular Tcl command name. Here is an example:

```tcl
package require oowidgets
namespace eval ::flash { }
oowidgets::widget ::flash::Label {
    constructor {path args} {
        my install ttk::label $path -flashtime 200
        my configure {*}$args
    }
    method flash {} {
        set fg [my cget -foreground]
        for {set i 0} {$i < 10} {incr i} {
            my configure -foreground blue
            update idletasks
            after [my cget -flashtime]
            my configure -foreground $fg
            update idletasks
            after [my cget -flashtime]
        }
    }
}
```

This widget can then be used, for example, like this:

```tcl
set fl [flash::label .fl -text "FlashLabel" -flashtime 50 -anchor center]
pack $fl -side top -padx 10 -pady 10 -fill both -expand true
$fl flash
```

For more examples, including creating composite widgets and using mixins, see the [tutorial](https://htmlpreview.github.io/?https://raw.githubusercontent.com/mittelmark/oowidgets/master/tutorial.html).

There is a sample project that uses TclOO and oowidgets to create megawidgets. The package `paul` demonstrates different programming concepts such as inheritance, composition and mixins.

- [paul::basegui :blue_book:](https://htmlpreview.github.io/?https://raw.githubusercontent.com/mittelmark/oowidgets/master/paul/basegui.html) -
  base class to build Tk applications, [code](paul/basegui.tcl)
- [paul::cbmixins :blue_book:](https://htmlpreview.github.io/?https://raw.githubusercontent.com/mittelmark/oowidgets/master/paul/cbmixins.html) -
  mixin classes for `ttk::combobox` to extend functionality (e.g., filtering, history), [code](paul/cbmixins.tcl)
- [paul::dlabel :blue_book:](https://htmlpreview.github.io/?https://raw.githubusercontent.com/mittelmark/oowidgets/master/paul/dlabel.html) -
  using inheritance to create a `ttk::label` with dynamic font-size adaptation, [code](paul/dlabel.tcl)
- [paul::history :blue_book:](https://htmlpreview.github.io/?https://raw.githubusercontent.com/mittelmark/oowidgets/master/paul/history.html) -
  class to provide history facilities to applications, [code](paul/history.tcl)
- [paul::htext :blue_book:](https://htmlpreview.github.io/?https://raw.githubusercontent.com/mittelmark/oowidgets/master/paul/htext.html) -
  composite widget providing a simple hypertext text widget to add help to Tk applications, [code](paul/htext.tcl)
- [paul::imedit :blue_book:](https://htmlpreview.github.io/?https://raw.githubusercontent.com/mittelmark/oowidgets/master/paul/imedit.html) -
  showcase using composition of widgets like `paul::labentry`, `tk.Text` and `ttk::label` to create a larger megawidget, [code](paul/imedit.tcl)
- [paul::labentry :blue_book:](https://htmlpreview.github.io/?https://raw.githubusercontent.com/mittelmark/oowidgets/master/paul/labentry.html) -
  using composition to combine a `ttk::label` and a `ttk::entry` widget, [code](paul/labentry.tcl)
- [paul::notebook :blue_book:](https://htmlpreview.github.io/?https://raw.githubusercontent.com/mittelmark/oowidgets/master/paul/notebook.html) -
  using inheritance to extend a `ttk::notebook` with new functionality to label and to move tabs, [code](paul/notebook.tcl)
- [paul::rotext :blue_book:](https://htmlpreview.github.io/?https://raw.githubusercontent.com/mittelmark/oowidgets/master/paul/rotext.html) -
  read-only text widget, useful for simple text based help pages, [code](paul/rotext.tcl)
- [paul::splittext :blue_book:](https://htmlpreview.github.io/?https://raw.githubusercontent.com/mittelmark/oowidgets/master/paul/splittext.html) -
   split a text widget into different views to edit different parts of a document without loosing focus, [code](paul/splittext.tcl)
- [paul::statusbar :blue_book:](https://htmlpreview.github.io/?https://raw.githubusercontent.com/mittelmark/oowidgets/master/paul/statusbar.html) -
  composite widget based on a `ttk::frame`, a `ttk::label` and a `ttk::progressbar`, [code](paul/statusbar.tcl)
- [paul::txmixins :blue_book:](https://htmlpreview.github.io/?https://raw.githubusercontent.com/mittelmark/oowidgets/master/paul/txmixins.html) -
  mixin classes for the `tk::text` widget to extend its functions, [code](paul/txmixins.tcl)
- [paul::tvmixins :blue_book:](https://htmlpreview.github.io/?https://raw.githubusercontent.com/mittelmark/oowidgets/master/paul/tvmixins.html) -
  mixin classes for the `ttk::treeview` widget to extend its functions, [code](paul/tvmixins.tcl)

Note: the package name was inspired by wiki code demonstrating how to create megawidgets with TclOO; some code ideas were adapted from that example.

**License:** BSD 3-Clause

**Snit vs oowidgets**

Here is an example widget in Snit. The above-mentioned `dlabel` (a `ttk::label` with dynamic font-size adaptation) looks like this:

![](images/dlabel.png)

Here is the Snit code:

```tcl
package require snit
namespace eval dgw { }
snit::widget  dgw::dlabel {
    component label
    option -text "Default"
    delegate method * to label
    delegate option * to label
    option -font ""
    constructor {args} {
        install label using ttk::label $win.lbl {*}$args
        $self configurelist $args
        if {$options(-font) eq ""} {
            set mfont [font create {*}[font configure TkDefaultFont]]
            $label configure -font $mfont
            set options(-font) $mfont
        }
        pack $label -side top -fill both -expand yes -padx 10 -pady 10
        bind  $label <Configure> [mymethod ConfigureBinding %W %w %h]
    }
    method AdjustFont {width height} {
        set cw [font measure $options(-font) $options(-text)]
        set ch [font metrics $options(-font)]
        set size [font configure $options(-font) -size]
        # shrink
        set shrink false
        while {true} {
            set cw [font measure $options(-font) $options(-text)]
            set ch [font metrics $options(-font)]
            set size [font configure $options(-font) -size]

            if {$cw < $width && $ch < $height} {
                break
            }
            incr size -2
            font configure $options(-font) -size $size
            set shrink true
        }
        # grow
        while {!$shrink} {
            set cw [font measure $options(-font) $options(-text)]
            set ch [font metrics $options(-font)]
            set size [font configure $options(-font) -size]
            if {$cw > $width || $ch > $height} {
                incr size -2 ;#set back
                font configure $options(-font) -size $size
                break
            }
            incr size 2
            font configure $options(-font) -size $size
        }
    }
    
    method ConfigureBinding {mwin width height} {
        bind $mwin <Configure> {}
        $self AdjustFont $width $height
        after idle [list bind $mwin <Configure> [mymethod ConfigureBinding %W %w %h]]
    }
}
```

And here the oowidgets code:

```tcl
package require oowidgets
namespace eval paul { }

oowidgets::widget ::paul::Dlabel {
    variable label
    constructor {path args} {
        my install ttk::label $path \
              -font [font create {*}[font configure TkDefaultFont]] \
              -text Default
        my configure {*}$args
        set label $path
        bind  $label <Configure> [callback ConfigureBinding %W %w %h]
    }
    method AdjustFont {width height} {
        set cw [font measure [my cget -font] [my cget -text]]
        set ch [font metrics [my cget -font]]
        set size [font configure [my cget -font] -size]
        # shrink
        set shrink false
        while {true} {
            set cw [font measure [my cget -font] [my cget -text]]
            set ch [font metrics [my cget -font]]
            set size [font configure [my cget -font] -size]

            if {$cw < $width && $ch < $height} {
                break
            }
            incr size -2
            font configure [my cget -font] -size $size
            set shrink true
        }
        # grow
        while {!$shrink} {
            set cw [font measure [my cget -font] [my cget -text]]
            set ch [font metrics [my cget -font]]
            set size [font configure [my cget -font] -size]
            if {$cw > $width || $ch > $height} {
                incr size -2 ;#set back
                font configure [my cget -font] -size $size
                break
            }
            incr size 2
            font configure [my cget -font] -size $size
        }
    }
    method ConfigureBinding {mwin width height} {
        bind $mwin <Configure> {}
        my AdjustFont $width $height
        after idle [list bind $mwin <Configure> [callback ConfigureBinding %W %w %h]]
    }
}

```

The main differences when using `oowidgets`:

- no hull widget; direct install of `ttk::label` without a frame
- Snit: `$self configurelist $args` — oowidgets: `my configure {*}$args`
- all methods and options are automatically delegated to the main widget as there is no hull widget
- not using an options array but `my cget`

Here's another example: the read-only text widget. Below is the Snit code (from before OOP was in the Tcl core), reimplemented with oowidgets:

```tcl
package require oowidgets
namespace eval ::test { }
::oowidgets::widget ::test::Rotext {
    variable textw
    constructor {path args} {
        # we need the real widget (underscore suffix)
        set textw ${path}_
        # Create the text widget; turn off its insert cursor
        my install tk::text $path -insertwidth 0 -border 5 -relief flat
        my configure {*}$args
    }
    # Disable the text widget's insert and delete methods
    # to make this read-only even if the user writes text.
    method insert {args} { } 
    method delete {args} { }
    # programmatically we can still insert and delete ...
    method ins {args} { $textw insert {*}$args  }
    method del {args} { $textw delete {*}$args  }
}
```

## CHANGES

- 2026-07-XX : 0.6.0
    - fix for mixin -append
    - adding tvoutliner mixin
    - starting tmedit example application — tmDoc-based editor for literate programming
    - switching documentation creation from pantcl to tmdoc
- 2025-03-06:
    - adding htext support
    - adding file-recent support using inifile for txfileproc mixin
    - adding a template example for paul::txtemplate
    - adding history class for cbmixins
- 2025-02-20 : 0.5.0
    - new public method mixin to add classes to the current object
    - new protected method option to create widget options
    - new paul widgets imedit, labentry and treeview mixins
    - sample application "Lisi - graphics made easy" to test the code extensively
- 2024-12-29 : 0.4.0 Making it Tcl 9 ready
    
## TODO

- delegate method?
- component declaration?
- Snit compatibility?
- Tcl 9 check (done)
