#!/usr/bin/env tclsh
#' ---
#' title: paul::splittext documentation
#' author: Detlef Groth, University of Potsdam, Germany
#' date: 2026-07-28
#' ---
#' 
#' `include paul/header.md`
#'
#' ```{.tcl eval=true echo=false results="hide"}
#' lappend auto_path .
#' ```
#' 
#' ## NAME
#'
#' **paul::splittext** - split text widget with peer-based view splitting.
#'
#' ## <a name='toc'></a>Table of Contents
#' 
#'  - [SYNOPSIS](#synopsis)
#'  - [DESCRIPTION](#description)
#'  - [COMMAND](#command)
#'  - [WIDGET OPTIONS](#options)
#'  - [WIDGET COMMANDS](#commands)
#'  - [KEY BINDINGS](#bindings)
#'  - [EXAMPLE](#example)
#'  - [SEE ALSO](#see)
#'  - [AUTHOR](#authors)
#'  - [COPYRIGHT](#copyright)
#'  - [LICENSE](#license)
#'  
#' ## <a name='synopsis'></a>SYNOPSIS
#' 
#' ```{.tcl eval=true echo=false results="hide"}
#' lappend auto_path [file join [file dirname [info script]] ..]
#' ```
#' 
#' ```
#' package require paul
#' paul::splittext pathName ?option value ...?
#' pathName text ?args?
#' pathName splitText vertical|horizontal|none
#' pathName configure -option value
#' pathName cget -option
#' ```
#'
#' ## <a name='description'></a>DESCRIPTION
#' 
#' **paul::splittext** is a composite mega-widget that provides a text editor
#' with split-view functionality using Tk peer text widgets. The widget creates
#' a panedwindow layout where the main text widget occupies the first pane and
#' a peer text widget (sharing the same text buffer) can be shown in a second pane.
#'
#' The user can split the window vertically or horizontally by pressing
#' <Control-x> and thereafter either the key 2 (vertical split) or 3 (horizontal split).
#' Splitting can be undone by pressing <Control-x> and thereafter the key 1.
#' Both views show the same content and editing in one view updates the other immediately.
#'
#' The widget is implemented as an oowidgets mega-widget. The outer host widget
#' is a `ttk::frame` containing a `panedwindow` with two frames. The main text
#' widget and its peer are each placed inside their respective frames with
#' auto-hiding scrollbars provided by `paul::basegui`.
#'
#' ## <a name='command'></a>COMMAND
#'
#' **paul::splittext** *pathName ?options?*
#' 
#' > Creates and configures a new **paul::splittext** widget using the Tk window id _pathName_ and the given *options*.
#'   The widget behaves like a standard text widget. All standard text widget methods
#'   are delegated to the underlying text widget.
#'  
#' ## <a name='options'></a>WIDGET OPTIONS
#' 
#' The **paul::splittext** widget supports all standard widget options inherited
#' from the underlying `ttk::frame`. Text-specific options can be set via the
#' **text** accessor method:
#'
#' ```
#' pathName text configure -background salmon -undo true
#' ```
#'
package require oowidgets
package require tkoo
package require paul

namespace eval ::paul { }

oowidgets::widget ::paul::Splittext {
    variable textw
    variable pwv
    variable pwh
    variable peer
    variable tframe
    variable pframe
    variable app
    variable splitOrientation

    constructor {path args} {
        set splitOrientation ""

        my install ttk::frame $path

        set app [paul::basegui new -toplevel false]

        set pwv [ttk::panedwindow $path.pwv -orient vertical]
        set pwh [ttk::panedwindow $path.pwh -orient horizontal]

        set tframe [ttk::frame $path.tframe]
        set pframe [ttk::frame $path.pframe]

        $pwv add $tframe -weight 1

        set textw [tkoo::text $tframe.text -undo true -wrap none]
        $app autoscroll $textw

        set peer [$textw peer create $pframe.text]
        $app autoscroll $peer

        pack $pwv -fill both -expand yes

        bind $textw <Control-x><Key-1> "[mymethod splitText none]; break"
        bind $textw <Control-x><Key-2> "[mymethod splitText vertical]; break"
        bind $textw <Control-x><Key-3> "[mymethod splitText horizontal]; break"
        bind $peer <Control-x><Key-1> "[mymethod splitText none]; break"
        bind $peer <Control-x><Key-2> "[mymethod splitText vertical]; break"
        bind $peer <Control-x><Key-3> "[mymethod splitText horizontal]; break"

        my configure {*}$args
    }

    #' 
    #' ## <a name='commands'></a>WIDGET COMMANDS
    #' 
    #' Each **paul::splittext** widget supports the following methods.
    #' 
    #' *pathName* **text** *?args?*
    #' 
    #' > Returns the underlying text widget path if called without arguments,
    #'   otherwise forwards the arguments to the text widget.
    #'   This is used to configure text-specific options or to call text widget methods.
    #'
    method text {args} {
        if {[llength $args] == 0} {
            return $textw
        }
        $textw {*}$args
    }

    #' 
    #' *pathName* **splitText** _orient_
    #' 
    #' > Split the view. _orient_ can be _vertical_ (side by side), 
    #'   _horizontal_ (top and bottom), or _none_ to undo splitting.
    #'
    method splitText {orient} {
        if {$orient eq "none"} {
            if {$splitOrientation ne ""} {
                set curpw [expr {$splitOrientation eq "vertical" ? $pwv : $pwh}]
                if {[llength [$curpw panes]] == 2} {
                    $curpw forget $pframe
                }
                set splitOrientation ""
            }
        } else {
            if {$splitOrientation eq $orient} return
            if {$splitOrientation ne ""} {
                set curpw [expr {$splitOrientation eq "vertical" ? $pwv : $pwh}]
                $curpw forget $tframe
                $curpw forget $pframe
            }
            set newpw [expr {$orient eq "vertical" ? $pwv : $pwh}]
            lassign [$newpw panes] inPw
            if {$inPw ne $tframe} {
                $newpw add $tframe -weight 1
            }
            $newpw add $pframe -weight 1
            pack forget $pwv $pwh
            pack $newpw -fill both -expand yes
            set splitOrientation $orient
        }
    }

    method unknown {method args} {
        $textw $method {*}$args
    }
}

#' 
#' ## <a name='bindings'></a>KEY BINDINGS
#'
#' The following default key bindings are available for splitting and unsplitting the view:
#'
#' - __Control-x 2__ - split the view vertically (side by side)
#' - __Control-x 3__ - split the view horizontally (top and bottom)
#' - __Control-x 1__ - undo splitting (show single view)
#'
#' These bindings work in both the main text widget and the peer text widget
#' when the view is split.
#'
#' 
#' ## <a name='example'></a>EXAMPLE
#' 
#' ```{.tcl eval=true}
#' # demo: splittext
#' package require paul
#' paul::splittext .txts
#' .txts text configure -background salmon -undo true
#' .txts insert end "# Split Text Example\n\n"
#' .txts insert end "This text widget can be split into two views.\n\n"
#' .txts insert end "Type (ar) and a space to see auto-replication in action!\n\n"
#' .txts insert end "## Markdown highlighting\n\n"
#' .txts insert end "> This is a blockquote with _emphasized text_.\n\n"
#' .txts insert end "Headers, blockquotes, emphasized text and strings are highlighted.\n\n"
#' .txts insert end "Try pressing:\n"
#' .txts insert end "  * Control-x 2  for vertical split\n"
#' .txts insert end "  * Control-x 3  for horizontal split\n"
#' .txts insert end "  * Control-x 1  to undo splitting\n\n"
#' .txts insert end "Both views show the same content and are synchronized.\n"
#' foreach col [list A B C] {
#'    .txts insert end "\n## Section $col\n\nSome text for section $col.\n\n"
#' }
#' .txts configure -borderwidth 5 -relief flat
#' .txts text mixin -append ::paul::txautorep
#' .txts text mixinInit txautorep [list (ar) auto-replication]
#' .txts text mixin -append ::paul::txhighlight
#' .txts text mixinInit txhighlight -mode md -highlights {{md header ^#.+} {md comment ^>.+} {md keyword _{1,2}[^_]+_{1,2}} {md string {"[^"]+"}}}
#' pack .txts -side top -fill both
#' ```
#'
#' ## <a name='see'></a>SEE ALSO
#'
#' - [oowidgets](../oowidgets/oowidgets.html)
#' - [txmixins](txmixins.html)
#'
#' ## <a name='authors'></a>AUTHOR
#'
#' The **paul::splittext** widget was written by Detlef Groth, University of Potsdam, Germany.
#'
#' ## <a name='copyright'></a>COPYRIGHT
#'
#' Copyright (c) 2025-2026  Detlef Groth, E-mail: dgroth(at)uni(minus)potsdam(dot)de
#' 
#' ## <a name='license'></a>LICENSE
#'
#' ```{.tcl eval=true id="license" echo=false}
#' include LICENSE
#' ```

if {[info exists argv0] && $argv0 eq [info script] && [regexp splittext $argv0]} {
    lappend auto_path [file join [file dirname [info script]] ..]
    package require paul
    if {[llength $argv] == 1 && [lindex $argv 0] eq "--version"} {
        puts [package version paul]
        destroy .
    } elseif {[llength $argv] >= 1 && [lindex $argv 0] eq "--demo"} {
        set section ""
        if {[llength $argv] == 2} {
            set section [lindex $argv 1]
        }
        set code [::paul::getExampleCode [info script] $section]
        eval $code
    } elseif {[llength $argv] == 1 && [lindex $argv 0] eq "--code"} {
        set code [::paul::getExampleCode [info script]]
        puts $code
        destroy .
    } elseif {[llength $argv] == 1 && ([lindex $argv 0] eq "--license")} {
        puts [::paul::getLicense [info script]]
        destroy .
    } elseif {[llength $argv] == 1 && ([lindex $argv 0] eq "--man" || [lindex $argv 0] eq "--markdown")} {
        puts [::paul::getMarkdown [info script]]
        destroy .
    } else {
        destroy .
        puts "\n    -------------------------------------"
        puts "     The paul::splittext widget for Tcl"
        puts "    -------------------------------------\n"
        puts "Copyright (c) 2025-2026  Detlef Groth, E-mail: dgroth(at)uni(minus)potsdam(dot)de\n"
        puts "License: BSD - License see manual page"
        puts "\nThe paul::splittext widget provides a text editor"
        puts "with split-view functionality using peer text widgets."
        puts ""
        puts "Usage: [info nameofexe] [info script] option\n"
        puts "    Valid options are:\n"
        puts "        --help    : printing out this help page"
        puts "        --demo    : runs a small demo application."
        puts "        --code    : shows the demo code."
        puts "        --license : printing the license to the terminal"
        puts "        --man     : printing the man page in pandoc markdown to the terminal"
        puts "\n\n      Hint: You can read the documentation like this:\n"
        puts "         tclsh [info script]  --man | pandoc -f Markdown -t plain | less"
        puts "         tclsh [info script]  --man | pandoc -f Markdown -t html | w3m -T text/html -"
        puts ""
    }
}
