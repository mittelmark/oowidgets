#' ---
#' title: paul::tx - mixins for the tk::text widget
#' author: Detlef Groth, Schwielowsee, Germany
#' Date : 2026-07-20
#' ---
#'
#' `include paul/header.md`
#'
#' ## NAME
#'
#' > **paul::tx** - oo::class mixins for the tk::text widget
#'
#' > The following mixins are implemented:
#'
#' > - [paul::txautorep](#txautorep) - abbreviation tool for text widgets
#'   - [paul::txblocksel](#txblocksel) - block selection for text widgets
#'   - [paul::txfileproc](#txfileproc) - file-save, file-new, file-open etc
#'      procedures for the text widget
#'   - [paul::txhighlight](#txhighlight) - syntax highlighting for text widgets
#'   - [paul::txindent](#txindent) - automatic indentation for text widgets
#'   - [paul::txmatching](#txmatching) - highlight matching parenthesis,
#'     brackets or braces
#'   - [paul::txpopup](#txpopup) - text editor edit menu popup
#'   - [paul::txtemplate](#txtemplate) - text editor file templates
#'   - [paul::txsplittext](#txsplittext) - split text widget into two views using peer widgets
#'   - [paul::txunicode](#txunicode) - entering Unicode characters
#'
#' ## <a name='synopsis'></a> SYNOPSIS
#'
#' ```{.tcl eval=true echo=false results="hide"}
#' lappend auto_path .
#' #package require paul
#' ```
#'
#' ```
#' package require paul
#' set txt [tkoo::text pathName ?option value ...?
#' oo::objdefine $txt mixin ?-append? Mixin ?Mixin ...?
#' $txt mixin Mixin ?option value ... Mixin option value?
#' pack $txt
#' ```
#'
#' ## <a name='example'></a> EXAMPLE
#'
#' ```{.tcl eval=true}
#' package require paul
#' set txt [tkoo::text .txtx -background salmon]
#' oo::objdefine $txt mixin ::paul::txautorep
#' $txt autorep [list (TM) \u2122 (C) \u00A9 (R) \u00AE (K) \u2654]
#' $txt insert end "# Autorep Example\n\n"
#' foreach col [list A B C] {
#'    $txt insert  end "# Header $col\n\n   Some more text.\n\n"
#' }
#' $txt insert end "  * item 1\n  * item 2\n  * Write (DG) and press enter\n  * "
#' pack $txt -side top -fill both -expand yes
#' set txt [tkoo::text .txty -background skyblue]
#' foreach col [list A B C] {
#'    $txt insert  end "# Header $col\n\n## Indent example\n\n"
#' }
#' $txt insert end "  * item 1\n  * item 2 (press return here)"
#' oo::objdefine $txt mixin paul::txindent paul::txfileproc
#' $txt txindent
#' $txt txfileproc
#' $txt file_open
#' pack $txt -side top -fill both -expand yes
#' ```
#'
#' ## <a name='mixins'></a> MIXINS
#'
#' <a name="txautorep"></a>**paul::txautorep** -  *oo::objdefine pathName
#'   mixin paul::txautorep*
#'
#' > Adds abbreviation support to an existing *tkoo::text* widget, which is a
#' wrapper for the *tk::text* widget using the Tk window id _pathName_.
#' The widget replaces abbreviations typed by the user with their expanded forms
#' based on a configurable mapping. Based on code in the Wiki page
#' https://wiki.tcl-lang.org/page/autoreplace started by Richard Suchenwirth.
#'
#' > Example:
#'
#' >
#' ```{.tcl eval=true}
#' # demo: txautorep
#' package require paul
#' set txt [tkoo::text .txta -background salmon]
#' oo::objdefine $txt mixin ::paul::txautorep
#' $txt autorep [list (TM) \u2122 (C) \u00A9 (R) \u00AE (K) \u2654]
#' $txt insert end "# Autorep Example\n\n"
#' foreach col [list A B C] {
#'    $txt insert  end "# Header $col\n\n   Some more text.\n\n"
#' }
#' $txt insert end "  * item 1\n  * item 2\n  * Write (DG) and press enter\n  * "
#' pack $txt -side top -fill both -expand yes
#' ```
#'

namespace eval ::paul {
    variable count
    set count 1
}
catch { rename ::paul::txautorep {} }

::oo::class create ::paul::txautorep {
    variable automap
    method autorep {{abbrev ""}} {
        set w [my widget]
        set automap [list (DG) {Detlef Groth\nUniversity of Potsdam}]
        array set opts $abbrev
        foreach key [array names opts] {
            lappend automap $key
            lappend automap $opts($key)
        }
        bind $w <KeyRelease-parenright> [mymethod Autochange %W]
    }
    method Autochange {win} {
        variable textw
        set w $win
        foreach {abbrev value} $automap {
            set n [string length $abbrev]
            if {[$w get "insert-$n chars" insert] eq $abbrev} {
                $w delete "insert-$n chars" insert
                $w insert insert [regsub -all {\\n} $value "\n"]
                break
            }
        }
    }
}

#' 
#' <a name="txblocksel"> </a>
#' <a name="txblocksel"></a>**paul::txblocksel** -  *oo::objdefine pathName mixin paul::txblocksel*
#' 
#' > Creates and configures the mixin *paul::txblocksel* for an text editor
#'   created with the *tkoo::text* widget command using the Tk window id
#'   _pathName_ and the given *options*.
#'
#' > The text widget supports the block selection of text using
#'   The Control-key together with left mouse down and cursor movement for selecting the text.
#' 
#' > So the steps are:
#' 
#' > * Control-ButtonPress-1 to activate block selection
#'   * Control-Button1-Motion to modify (increase/decrease) the selection
#'   * Control-x to cut selection, Control-c to copy selection to clipboard
#' 
#' > This mixin widget code is just an adaption from the Wiki code written by Martin Eder here:
#'   [Simple Block Selection for Text Widget](https://wiki.tcl-lang.org/page/Simple+Block+Selection+for+Text+Widget).
#' 
#' > The widget mixin currently has no options and public methods which should be used.
#' 
#' > Example:
#' 
#' >
#' ```{.tcl eval=true}
#' # demo: txblocksel
#' catch { destroy .txt}
#' set txt [tkoo::text .txt -background salmon]
#' oo::objdefine $txt mixin ::paul::txblocksel
#' .txt insert end "\nHint:\n\n* Press Ctrl-Button-1 and then, by holding move the mouse\n"
#' .txt insert end "to the bottom right.\n* For cut, copy and paste use Control-X, Control-C and Control-v.\n"
#' .txt insert end "Please note the uppercase X and C and the lowercase v!\n"
#' .txt tag configure hint -foreground #1166ff
#' .txt tag add hint 1.0 8.end
#' .txt insert end "\n\nBlock selection!\n\n"
#' foreach col [list A B C] {
#'    .txt insert end "# Header $col\n\nSome text\n\n"
#'    .txt insert end "Hello"
#'    .txt insert end "\n\n"
#' }
#' .txt configure -borderwidth 10 -relief flat
#' pack .txt -side top -fill both -expand yes -padx 5 -pady 5
#' pack [tk::text .txt2] -side top -fill both -expand yes -padx 5 -pady 5
#' ```
#'
# https://wiki.tcl-lang.org/page/Simple+Block+Selection+for+Text+Widget
# }

catch { rename ::paul::txblocksel {} }
::oo::class create ::paul::txblocksel {
    variable spos
    variable win
    method txblocksel {args} {
        set win [my widget]
        set spos "1"
        ## using Text will use this on all text widgets of the
        ## application, using $win seems to fail on Ctrl-x and
        ## Ctrl-c for whatever reason
        bind $win <Control-ButtonPress-1> [mymethod Mouse_down %W %x %y]
        bind $win <Control-Button1-Motion> [mymethod Block_sel %W %x %y]
        ## using uppercase X and C to avoid clashes with
        ## CUA's C-x and C-c
        bind Text <Control-Key-X>  [mymethod Copy_blocksel %W 1]
        bind Text <Control-Key-C> [mymethod Copy_blocksel %W 0]
    }
    method Block_sel {wid x y} {
        $wid tag remove sel 0.0 end
        set fpos [split [$wid index "@$x,$y"] "."]
        for {set sl [lindex $spos 0]} {$sl <= [lindex $fpos 0]} {incr sl} {
            $wid tag add sel "$sl.[lindex $spos 1]" "$sl.[lindex $fpos 1]"
        }
    }
    method Mouse_down {wid x y} {
        $wid mark set insert "@$x,$y"
        $wid tag remove sel 0.0 end
        set spos [split [$wid index insert] "."]
    }
    method Copy_blocksel {wid {cutit 0}} {
        if {$wid eq $win} {
            set starttag [$wid index end]
            set mseltxt ""
            while {[set curmtag [$wid tag prevrange sel $starttag]] != ""} {
                set msta [lindex $curmtag 0]
                set msto [lindex $curmtag 1]
                set mseltxt "[$wid get $msta $msto]\n$mseltxt"
                if {$cutit == 1} {$wid delete $msta $msto}
                set starttag [lindex $curmtag 0]
            }
            if {$mseltxt != ""} {
                clipboard clear
                clipboard append -- $mseltxt
            }
        }
    }
}


#' <a name="txfileproc"></a>**paul::txfileproc** -  *oo::objdefine pathName mixin paul::txfileproc*
#' 
#' > Adds methods to load and save the content of the text widget from and to files. The following methods are available:
#' 


catch { rename ::paul::txfileproc {} }
::oo::class create ::paul::txfileproc {
    variable lastfile
    variable lastfiles
    variable lastdir
    variable options
    variable win
    variable recentmenu
    #' - _cmdName_ - __txfileproc__ _?args?_
    #' 
    #' > initialize the txfileproc mixin with the given arguments the following arguments are supported:
    #'
    #' > - _filecallback_ - the command  executed if a file is loaded or saved, default: empty string
    #'   - _filerecentcommand_ - the command to be executed for opening a recent file, default: empty string, so just file is opened
    #'   - _filetypes_ - the default file type list for opening and saving files
    #'   - _filename_ - the file to load per default, if the string new is given, will create a new empty file
    #'
    #' > Example:
    #' 
    #' > 
    #' ```{.tcl eval=true}
    #' package require paul
    #' set txt [tkoo::text .txtfp -background salmon]
    #' oo::objdefine $txt mixin ::paul::txfileproc
    #' $txt txfileproc
    #' $txt file_open
    #' pack $txt -side top -fill both -expand yes
    #' ```
    #' 
    method txfileproc {args} {
        set win [my widget]
        set recentmenu $win.recent
        array set options [list -filecallback "" -filetypes { {{Text Files} {.txt}} {{All Files} {*.*}} } \
                           -filename new -filerecentcommand ""]
        foreach {key val} $args {
            set options($key) $val
        }
        set lastfile $options(-filename)
        if {$lastfile eq "new"} {
            set lastdir [pwd]
        } else {
            set lastdir [file dirname $lastfile]
        }
        set lastfiles [list]
        bind $win <Destroy> [mymethod file_exit]
    }
    #' - _cmdName_ - **file_exit**
    #' 
    #' > Asks the user to save the file if it was modified in the text widget.
    #'   then exits the application.
    #'   If there is no file name set until now, a file dialog will be displayed
    #'   to allow the user to select its file.
    #'
    method file_exit {} {
        set win [my widget]
        if {$lastfile in [list "*new*" "new"]} {
            my file_save_as
        }
        if {[$win edit modified]} {
            set answer [tk_messageBox -title "File modified!" -message "Do you want to save changes?" -type yesnocancel -icon question]
            switch -- $answer  {
                yes  {
                    my file_save
                }
                cancel { return }
            }
        }
        #exit 0
    }
    #' - _cmdName_ - **file_get**
    #' 
    #' > Returns the  filename of the currently loaded file.
    #'
    method file_get {} {
        return $lastfile
    }
    #' - _cmdName_ - **file_new**
    #' 
    #' > Creates a new empty file. If the current file was modified the 
    #'   user is asked to save the file before loading a new file.
    #'
    method file_new {} {
        if {[$win edit modified]} {
            set answer [tk_messageBox -title "File modified!" -message "Do you want to save changes?" -type yesnocancel -icon question]
            switch -- $answer  {
                yes  {
                    my file_save
                }
                cancel { return }
            }
        }
        $win delete 1.0 end
        set lastfile "new"
        if {$options(-filecallback) ne ""} {
            {*}$options(-filecallback) new $lastfile
        }
        event generate $win <<FileChanged>>
        return "new"
    }
    #' - _cmdName_ - **file_open** *?filename?*
    #' 
    #' > Opens a new file which is selected by the user. If the current file was modified the 
    #'   user is asked to save the file before loading the file. If there is no file name given
    #'   the a file dialog will be displayed to allow the user to select its file.
    #'
    method file_open {{filename ""}} {
        if {[$win edit modified]} {
            set answer [tk_messageBox -title "File modified!" -message "Do you want to save changes?" -type yesnocancel -icon question]
            switch -- $answer  {
                yes  {
                    my file_save
                }
                cancel { return }
            }
        }
        if {$filename eq ""} {
            set ftypes $options(-filetypes)
            if {$lastfile ne "" && $lastfile ne "new"} {
                set ext [file extension $lastfile]
            }
            set idx [lsearch -index 1 $options(-filetypes) [file extension $lastfile]]
            if {$idx > -1} {
                set ftypes [linsert $options(-filetypes) 0 [lindex $options(-filetypes) $idx]]
            }
            set filename [tk_getOpenFile -filetypes $ftypes -initialdir $lastdir]
        }
        if {$filename ne ""} {
            if {[catch {open $filename r} infh]} {
                tk_messageBox -title "Info!" -icon info -message "Cannot open $filename: $infh" -type ok
            } else {
                $win delete 1.0 end
                while {[gets $infh line] >= 0} {
                    $win insert end "$line\n"
                }
                close $infh
                set lastfile $filename
                set lastdir [file dirname $filename]
                $win edit modified false
                if {$options(-filecallback) ne ""} {
                    {*}$options(-filecallback) open $lastfile
                }
                my PushFile
                event generate $win <<FileChanged>>
            }
        }
        return $filename
    }
    #' - _cmdName_ - **file_recent** *?files?*
    #' 
    #' > Returns a list of the recently edited/opened files or if a list of
    #'   files is given loads these files as recent files.
    #'
    method file_recent {{files {}}} {
        if {[llength $files] > 0} {
            set lastfiles $files
            set lastfile [lindex $files 0]
        } else {
            set t {}
            foreach i $lastfiles {if {[lsearch -exact $t $i]==-1} {lappend t $i}}
            set lastfiles $t
            return $t
        }
    }
    #' - _cmdName_ - **file_save**
    #' 
    #' > Saves  the content of the text widget into the currently loaded file.
    #'   If there is no file name set until now, a file dialog will be displayed
    #'   to allow the user to select its file.
    #'
    method file_save {{filename ""}} {
        variable lastfile
        if {$lastfile in [list "*new*" "new"]} {
            set file [my file_save_as]
        } elseif {$filename eq ""} {
            set file $lastfile
        } else {
            set file $filename
        }
        if {$file ne ""} {
            set out [open $file w 0600]
            puts $out [$win get 1.0 end]
            close $out
            set lastfile $file
            set lastdir [file dirname $lastfile]
            $win edit modified false
            if {$options(-filecallback) ne ""} {
                {*}$options(-filecallback) save $lastfile
            }
            my PushFile
            event generate $win <<FileSaved>>
        }
        return $file
    }
    #' - _cmdName_ - <b>file\_save\_as</b>
    #' 
    #' > Saves  the content of the text widget into the file selected by the user.
    #'
    method file_save_as {{initialfile ""}} {
        unset -nocomplain savefile
        set filename [tk_getSaveFile -filetypes $options(-filetypes) -initialdir $lastdir -initialfile $initialfile]
        if {$filename ne ""} {
            set out [open $filename w 0600]
            puts $out [$win get 1.0 end]
            close $out
            set lastfile $filename
            set lastdir [file dirname $filename]
            $win edit modified false
            if {$options(-filecallback) ne ""} {
                {*}$options(-filecallback) saveas $lastfile
            }
            my PushFile
            event generate $win <<FileChanged>>
            event generate $win <<FileSaved>>
        }
        return $filename
    }
    #' - _cmdName_ - **menu_file_recent**
    #' 
    #' > Creates a recent file menu at the .recent hierarchy.
    #'

    method menu_file_recent { } {
        set files [my file_recent]
        if {![winfo exists $recentmenu]} {
            menu $recentmenu -tearoff false -postcommand [mymethod UpdateFileRecent]
            for {set i 1} {$i < 11} {incr i 1} {
                $recentmenu add command -label "$i ..." -underline 0  -state disabled
            }
        }
        my UpdateFileRecent
    }
    method UpdateFileRecent {} {
        set files [my file_recent]
        for {set i 1} {$i < 11} {incr i 1} {
            if {$i == 10} {
                set und 1
            } else {
                set und 0
            }
            if {[llength $files] >= $i} {
                set file [lindex $files [expr {$i-1}]]
                if {$options(-filerecentcommand) eq ""} {
                    $recentmenu entryconfigure [expr {$i-1}] -label "$i [file tail $file]" -underline $und  \
                          -state active -command [mymethod file_open $file]
                } else {
                    $recentmenu entryconfigure [expr {$i-1}] -label "$i [file tail $file]" -underline $und  \
                          -state active -command [list $options(-filerecentcommand) $file]
                }
            } else {
                $recentmenu entryconfigure [expr {$i-1}] -label "$i ..." -underline $und  \
                      -state disabled
            }
        }
    }
    #' - _cmdName_ - **getFileRecentMenu**
    #' 
    #' > Returns the file recent menu path, can be used to integrate the file recent
    #' menu a File menu entry cascade of a Tk application
    #'
    method getFileRecentMenu { } {
        my menu_file_recent
        return $recentmenu
    }
    method PushFile {} {
        my variable lastfiles
        my variable lastfile
        set lastfiles [linsert $lastfiles 0 $lastfile]
    }
}
#' <a name="txhighlight"></a>**paul::txhighlight** -  *oo::objdefine pathName mixin paul::txhighlight*
#' 
#' Adds methods to to use syntax highlight using the Tk window id _pathName_ and 
#' the given *options*. The widgets supports text highlighting for different file
#' types by providing tag names and regular expressions.
#'
#' __Example:__
#' 
#' ```{tcl eval=FALSE}
#' # demo: txhighlight
#' package require paul
#' tkoo::text .top -borderwidth 5 -relief flat -font "{Dejavu Sans Mono} 14"
#' .top mixin -append ::paul::txhighlight
#' .top txhighlight
#' .top addHighlights {{md header ^#.+}
#'                    {md comment ^>.+}
#'                    {md keyword _{1,2}[^_]+_{1,2}}
#'                    {md string {"[^"]+"}}}
#' pack .top -side top -fill both -expand true ;#"
#' # create sample Markdown text and insert it
#' .top insert end "# Header example\n\n"
#' .top insert end "_keyword_ example\n"
#' .top insert end "Some not highlighted text\n"
#' .top insert end "> some markdown quote text\n\n"
#' .top insert end "## Subheader\n\n"
#' .top insert end "Some more standard text with two \"strings\" which are \"inside!\""
#' .top insert end "\n\n## Tcl\n\nTcl be with you!\n\n## EOF\n\nThe End\n"
#' .top insert 3.0 "\nSome text\nSome more text"
#' .top mode md
#'
#' update idletasks
#' after 2000
#' update idletasks
#' after 2000
#' # switch to SQL highlight which is embedded per default
#' .top delete 1.0 end
#' .top insert end "select * from temp limit 10;\n -- a comment in SQL\ndrop table temp;\n"
#' .top mode sql
#' ```
#'
#' __Methods__
#'

catch { rename ::paul::txhighlight {} }

::oo::class create ::paul::txhighlight {
    variable lastfile
    variable lastmode
    variable modified
    variable tags
    variable id
    variable textw
    variable options
    #' - _cmdName_ - __txhighlight__ _?args?_
    #' 
    #' > Initialize the txhighlight mixin with the given arguments the following arguments are supported:
    #'
    #' > - _-mode_ - the highlight mode, can be sql, md (Markdown), py (Python) etc
    #'   - _-highlightcommand_  *proc* - a possible command to be used for highlighting, default: empty string, i.e. none
    #'   - _-highlights_ *list* - a nested list with highlights first element file type, second tag, third regular expression
    #' 
    #' > The following widget tags are created and can be used for highlighting and can be as well
    #'   as well configured by the user to change the appearance:
    #' 
    #' > - *header, comment, highlight, keyword, operator, string, package, class, method, proc*
    #' 
    method txhighlight {args} {
        array set options [list \
            -mode "" \
            -highlightcommand "" \
            -highlights [list {tcl highlight "^(itcl|oo|snit)::\[a-zA-Z0-9 \]+"} \
                         {tcl highlight "^ *(method|constructor|typeconstructor|destructor|typedestructor|proc) *\[a-zA-Z0-9 \]+"} \
                         {tcl package "^ *(package|source).+"} \
                         {tcl comment "^ *#.*"} \
                         {tcl comment " ;#.+"} \
                         {txt package "^!+.+"} \
                         {txt comment "^ *.+\$"} \
                         {sql string  {".+?"}} \
                         {sql highlight {\m(asc|all|attach|begin|between|by|commit|create|database|desc|detach|distinct|drop|except|exists|filter|from|full|glob|group|having|if|in|index|inner|insert|intersect|into|is|isnull|join|like|limit|match|natural|not|notnull|on|or|order|order|outer|pragma|primary|range|regexp|right|select|table|temp|transaction|trigger|union|unique|update|using|view|where|with|without)\M}} \
                         {sql comment "^ *--.+\$"} \
                         ]]


        set textw [my widget]
        foreach {key val} $args {
            set options($key) $val
        }
        $textw tag configure header -underline 0 -foreground "dark blue"
        $textw tag configure highlight -foreground blue
        $textw tag configure keyword -foreground blue
        $textw tag configure operator -foreground blue
        $textw tag configure string -foreground magenta
        $textw tag configure package -foreground "#aa6633"
        $textw tag configure class -foreground "#33cc99"
        $textw tag configure method -foreground "#33aa88"
        $textw tag configure proc -foreground "#33aa88"
        $textw tag configure comment -underline 0 -foreground "#999999"
        bind $textw <KeyPress> [mymethod Keypress %K]
        set id -1
        set lastfile ""
        set lastmode ""
        set tags [list header comment highlight string package class method proc operator]
        set modified false
        #trace add execution $textw enter [mymethod textenter]
        trace add execution $textw leave [mymethod Textleave]
    }
    #' - _cmdName_ - __mode__ _value_
    #' 
    #' > Sets the current highlighting mode, usually based on a file extension like 'md', 'sql', 'tcl' etc.
    #'   and updates the highlighting.
    #' 
    method mode {value} {
        set options(-mode) $value
        my doHighlights $options(-mode)
    }
    method Textleave {args} {
        if {[lindex $args 0 1] eq "insert"} {
            #puts "current: [[lindex $args 0 0] index end]"
            if {$id == -1} {
                set id 0
                after 1000 [mymethod updateHighlight]
            }
        }
    }
    method updateHighlight {} {
        if {$options(-mode) ne ""} {
            my doHighlights $options(-mode)
            update
        }
        set id -1
    }
    method renewHilights {value}  {
        set m [lindex [lindex $value 0] 0]
        set idx [lsearch -index 0 -all -not $options(-highlights) $m]
        set options(-highlights) [lmap a $idx { lindex $options(-highlights) $a } ]
        # add new highlights
        foreach val $value {
            lappend options(-highlights) $val
        }
    }
    #' - _cmdName_ - __addHighlights__ _value_
    #' 
    #' > Adds more highlightings after the intialization of the widget. Value is a nested list where 
    #'   each list item has three elements, the first is the mode, the second is one of the 
    #'   supported tags and the third is a regular expression on which text these tags
    #'   should be applied.
    #' 
    method addHighlights {value} {
        foreach val $value {
            lappend options(-highlights) $val
        }
    }
    method Keypress {key} {
        if {$key eq "Return" || $key eq "space" || ![regexp {[a-zA-Z0-9]} $key]} {
            if {$lastmode ne ""} {
                my doHighlights $lastmode
            } else {
                my doHighlights ""
            }
        }
    }
    #' - _cmdName_ - __doHighlights__ _mode_
    #' 
    #' > Do the actual highlighting for the given mode.
    #' 
    method doHighlights {{mode tcl}} {
        set text $textw
        if {$options(-highlightcommand) ne ""} {
            $options(-highlightcommand) $text
            return
        }
        if {$lastfile ne ""} {
            set mode [string tolower [string range [file extension $lastfile] 1 end]]
        }
        set lastmode $mode
        foreach tag [$text tag names] {
            if {[lsearch $tags $tag] != -1} {
                $text tag remove $tag 1.0 end
            }
        }
        foreach tps $options(-highlights) {
            foreach {tp tag regex} $tps {
                if {$tp eq $mode} {
                    ::paul::ForText $text -regexp -nocase $regex 1.0 end {
                        $text tag add $tag matchStart matchEnd
                    }
                }
            }
        }
    }
    method isModified {} {
        return [$textw edit modified]
    }
}

proc ::paul::ForText {w args} {
    # initialize search command; we may add to it, depending on the
    # arguments passed in...
    set searchCommand [list $w search -count ::paul::count]
    # Poor man's switch detection
    set i 0
    while {[string match {-*} [set arg [lindex $args $i]]]} {
        if {[string match $arg* -regexp]} {
            lappend searchCommand -regexp
            incr i
        } elseif {[string match $arg* -elide]} {
            lappend searchCommand  -elide
            incr i
        } elseif {[string match $arg* -nocase]} {
            lappend searchCommand  -nocase
            incr i
        } elseif {[string match $arg* -exact]} {
            lappend searchCommand  -exact
            incr i
        } elseif {[string compare $arg --] == 0} {
            incr i
            break
        } else {
            return -code error "bad switch \"$arg\": must be\
            --, -elide, -exact, -nocase or -regexp"
        }
    }
    # parse remaining arguments, and finish building search command
    foreach {pattern start end script} [lrange $args $i end] {break}
    lappend searchCommand $pattern matchEnd searchLimit
    # make sure these are of the canonical form
    set start [$w index $start]
    set end [$w index $end]
    
    # place marks in the text to keep track of where we've been
    # and where we're going
    $w mark set matchStart $start
    $w mark set matchEnd $start
    $w mark set searchLimit $end
    
    # default gravity is right, but we're setting it here just to
    # be pedantic. It's critical that matchStart and matchEnd have
    # left and right gravity, respectively, so that any text inserted
    # by the caller duing the search won't normally (*) cause an infinite
    # loop. 
    # (*) If the script inserts text after the matchEnd mark, and the
    # text that was added matches the pattern, madness will ensue.
    $w mark gravity searchLimit right
    $w mark gravity matchStart left
    $w mark gravity matchEnd right
    
    # finally, the part that does useful work. Keep running the search
    # command until we don't find anything else. Each time we find 
    # something, adjust the marks and execute the script
    while {1} {
        #set cmd $searchCommand
        set index [eval $searchCommand]
        if {[string length $index] == 0} break
        $w mark set matchStart $index
        $w mark set matchEnd  [$w index "$index + $::paul::count c"]
        uplevel $script
    }
}

#'
#' <a name="txindent"></a>**paul::txindent** -  *oo::objdefine pathName mixin paul::txindent*
#' 
#' > Adds indenting capabilities to an existing *tkoo::text* widget, which is a wrapper for the *tk::text* widget using the Tk window id _pathName_ .
#' The widget indents every new line based on the initial indention of the previous line.
#' Based on code in the Wiki page https://wiki.tcl-lang.org/page/auto-indent started by Richard Suchenwirth.
#'
#' >Example:
#' 
#' > 
#' ```{.tcl eval=true}
#' package require paul
#' set txt [tkoo::text .txti -background skyblue]
#' foreach col [list A B C] { 
#'    $txt insert  end "# Header $col\n\n   Some more text.\n\n"
#' }
#' $txt insert end "  * item 1\n  * item 2 (press return here)"
#' oo::objdefine $txt mixin paul::txindent
#' $txt txindent
#' pack $txt -side top -fill both -expand yes
#' ```
#' 

catch { rename ::paul::txindent {} }
::oo::class create ::paul::txindent {
    method txindent {} {
        set w [my widget]
        bind $w <Return> "[mymethod iindent]; break"
    }
    method iindent {{extra "    "}} {
        set w [self]
        set lineno [expr {int([$w index insert])}]
        set line [$w get $lineno.0 $lineno.end]
        regexp {^(\s*)} $line -> prefix
        if {[string index $line end] eq "\{"} {
            tk::TextInsert $w "\n$prefix$extra"
        } elseif {[string index $line end] eq "\}"} {
            if {[regexp {^\s+\}} $line]} {
                $w delete insert-[expr [string length $extra]+1]c insert-1c
                tk::TextInsert $w "\n[string range $prefix 0 end-[string length $extra]]"
            } else {
                tk::TextInsert $w "\n$prefix"
            }
        } else {
            tk::TextInsert $w "\n$prefix"
        }
    }
    #unexport iindent
}
#'
#' <a name="txmatching"></a>**paul::txmatching** -  *oo::objdefine pathName mixin paul::txmatching*
#' 
#' > Adds a matching parenthesis, brackets or braces behaviour.
#' If the user enters an unmatched parenthesis, bracket or brace it is highlighted,
#' if the matching closing character is entered it the region between these two characters
#' is shortly highlighted and thereafter the higlighting is removed.
#' Based on code in the Wiki page https://wiki.tcl-lang.org/page/Tk+Text+Window+Brace+Parenthesis%2C+and+Bracket+Matching
#'
#' > Example:
#' 
#' > 
#' ```{.tcl eval=true}
#' # demo: txmatching
#' package require paul
#' set txt [tkoo::text .txtm -background salmon -font "Courier 18"]
#' $txt insert  end "Start typing some text containing\n"
#' $txt insert end "* parenthesis ( and )\n"
#' $txt insert end "* brackets    \[ and \]\n"
#' $txt insert end "* braces      { and }\n\n"
#' $txt insert end "Unicode adding works as well\nPress Ctrl-Shift-u and then write 4 digits ...\n\n"
#' oo::objdefine $txt mixin paul::txmatching paul::txunicode
#' $txt matchbrace
#' $txt matchparen
#' $txt matchbracket
#' $txt unicode Control-Key-U
#' pack $txt -side top -fill both -expand yes
#' ### adding your own additional bindings is still possible
#' bind $txt <KeyRelease> +[list puts "now pressed %K"]
#' ```
#' 

namespace eval ::paul::matching {
    # return -1 if  idx1 if before idx2
    # return 1 if idx1 is after idx2
    # return 0 if idx1 is same as idx2
    proc idxCompare { idx1 idx2 } {
        if { "$idx1" eq "$idx2" } { return 0 }
        lassign [split $idx1 . ] r1 col1
        lassign [split $idx2 . ] r2 col2
        if { $r1 < $r2 } { return -1; }
        if { $r1 > $r2 } { return 1; }
        if { $col1 < $col2 } { return -1; }
        return 1;
    }
    
    proc markUnBalanced { w char matchChar tag2apply } {
        set matched {}
        set unmatched {}
        set unmatchedEnd {}
        $w tag remove $tag2apply 1.0 end
        set tempCharIndexs  [ $w search -forward  -all "\\$char" 1.0 ]
        set tempMatchIndexs [ $w search -forward -all "\\$matchChar" 1.0]
        set charIndexs  [ $w search -forward -all $char 1.0 ]
        set matchIndexs [ $w search -forward  -all $matchChar 1.0 ]
        
        foreach idx $tempCharIndexs {
            set rIdx [ lsearch $charIndexs [ $w index $idx+1c ] ]
            if { $rIdx >= 0 } {
                set charIndexs [lreplace $charIndexs $rIdx $rIdx ]
            }
        }
        foreach idx $tempMatchIndexs {
            set rIdx [ lsearch $matchIndexs  [ $w index $idx+1c ] ]
            if { $rIdx >= 0 } {
                set matchIndexs [lreplace $matchIndexs $rIdx $rIdx ]
            }
        }
        if { [llength $charIndexs ] == 0 } {
            set unmatchedEnd $matchIndexs
        } elseif { [llength $matchIndexs ] == 0 } {
            set unmatched $charIndexs
        } elseif { [llength $charIndexs ] == 1 && [llength $matchIndexs ] == 1  } {
            if { [idxCompare [lindex $charIndexs 0  ] [lindex $matchIndexs 0  ]  ] > 0 } {
                set matchedEnd [lindex $matchIndexs 0  ]
                set unmatched [lindex $charIndexs 0  ]
            }
        } else {
            foreach endIdx $matchIndexs {
                set c 0
                while { $c < [llength $charIndexs ]  &&  [idxCompare [lindex $charIndexs $c ] $endIdx ] < 0 } {
                    incr c ;
                }
                incr c -1;
                if {  $c >= [llength $charIndexs ] ||  $c < 0 } {
                    lappend unmatchedEnd $endIdx
                } else {
                    lappend matched [list [lindex $charIndexs $c ] $endIdx ]
                    set charIndexs [lreplace $charIndexs $c $c ]
                }
            }
            set unmatched $charIndexs
        }
        if { [llength $unmatched ] } {
            foreach idx $unmatched {
                $w tag add $tag2apply $idx $idx+1c
            }
        }
        if { [llength $unmatchedEnd ] } {
            foreach idx $unmatchedEnd  {
                $w tag add $tag2apply $idx  $idx+1c
            }
        }
        return $matched
    }
    proc genericHandler { w inputChar  char matchChar matchtag unmatchtag } {
        set matched  [ markUnBalanced $w $char $matchChar $unmatchtag ]
        set idx ""
        if { "$inputChar" eq $matchChar  ||  [$w get insert-1c insert ] eq $matchChar } {
            set idx [$w index insert-1c ]
        } elseif { [$w get insert insert+1c] eq $matchChar  } {
            set idx [$w index insert ]
        }
        if { $idx ne "" } {
            set matchpair [ lsearch -inline -index 1 $matched $idx ]
            if { [llength $matchpair ] } {
                $w tag add $matchtag {*}$matchpair+1c
                after 1000 [list $w tag remove $matchtag {*}$matchpair+1c ]
            }
        }
        
        if { "$inputChar" eq $char  ||  [$w get insert-1c insert ] eq $char } {
            set idx [$w index insert-1c ]
        } elseif { [$w get insert insert+1c] eq $char  } {
            set idx [$w index insert ]
        }
        if { $idx ne "" } {
            set matchpair [ lsearch -inline -index 0 $matched $idx ]
            if { [llength $matchpair ] } {
                $w tag add $matchtag {*}$matchpair+1c
                after 1000 [list $w tag remove $matchtag {*}$matchpair+1c   ]
            }
        }
    }
    proc handleBracket { w input matchtag unmatchtag } {
        genericHandler $w $input "\[" "\]" $matchtag $unmatchtag
    }
    proc handleParenthesis { w input matchtag  unmatchtag } {
        genericHandler $w $input "\(" "\)" $matchtag $unmatchtag
    }
    proc handleBrace { w input matchtag  unmatchtag } {
        genericHandler $w $input "\{" "\}" $matchtag $unmatchtag
    }
}

catch { rename ::paul::txmatching {} }
::oo::class create ::paul::txmatching {
    method matchparen {{cols {#b3ccff #ff3333}}} {
        set w [my widget]
        $w tag configure matchingParen   -background [lindex $cols 0]
        $w tag configure unmatchingParen -background [lindex $cols 1]
        bind $w <KeyRelease> {
            %W handleTags %W %A
        }
        bind $w <ButtonRelease> {
            %W handleTags %W %A
        }
    }
    method matchbrace {{cols {#ffccff #ff704d}}} {
        set w [my widget]
        $w tag configure matchingBrace   -background [lindex $cols 0]
        $w tag configure unmatchingBrace -background [lindex $cols 1]
        bind $w <KeyRelease> {
            %W handleTags %W %A
        }
        bind $w <ButtonRelease> {
            %W handleTags %W %A
        }
    }
    method matchbracket {{cols {#ccffdd #ff704d}}} {
        set w [my widget]
        $w tag configure matchingBracket   -background [lindex $cols 0]
        $w tag configure unmatchingBracket -background [lindex $cols 1]
        bind $w <KeyRelease> {
            %W handleTags %W %A
        }
        bind $w <ButtonRelease> {
            %W handleTags %W %A
        }
    }
    method handleTags {w a} {
        set tnames [$w tag names]
        if {[lsearch $tnames matchingParen] > -1} {
            ::paul::matching::handleParenthesis $w $a matchingParen unmatchingParen
        }
        if {[lsearch $tnames matchingBrace] > -1} {
            ::paul::matching::handleBrace $w $a matchingBrace unmatchingBrace
        }
        if {[lsearch $tnames matchingBracket] > -1} {
            ::paul::matching::handleBracket $w $a matchingBracket unmatchingBracket
        }
    }
}

#' 
#' <a name="txpopup"> </a>
#' *pathName mixin* **txpopup** *?-option value ...?*
#' 
#' > Creates and configures the mixin *paul::txpopup* for a text editor 
#'   providing an edit menu popup for a *tkoo::text* object using the Tk window 
#'   id _pathName_ and the given *options*. 
#' 
#' > The text widget then supports the typical right click popup operations
#'   for the text widget like undo/redo, copy, paste, delete etc.
#'   It comes with a set of default bindings which can be disabled quite easily, 
#'   see below for an example.
#'
#' > The following options are available:
#'
#' > - *-redokey* *sequence* - the key sequence to redo an operation, default: *Control-y*
#'   - *-popupkey* *sequence* - the key sequence to open the popup, usually right mouse click, so default: *Button-3*
#'   - *-toolcommand*  *procname* - the name of a procedure which is called when the tool command is executed, default empty string, none
#' 
#' > The following public method is available:
#' 
#' > - *editMenu* - show the popup menu, usually the right mouse click is bound to
#'     to display the menu, but the user can create additional key bindings.
#'   - *getEditMenu* - returns the edit menu path, can be used to integrate the edit menu
#'     into the main menubar of a Tk application
#'
#' > Example:
#' 
#' > 
#' ```{.tcl eval=true}
#' # demo: txpopup
#' set tvp [tkoo::text .tvp -undo true]
#' $tvp mixin paul::txpopup
#' $tvp insert end "\nHint\n\nPress right mouse click\n and see the"
#' $tvp insert end "popup menu with context dependent active or inactive entries!\n\n"
#' foreach col [list A B C] {
#'    $tvp insert  end "# Header $col\n\nSome text\n\n"
#'    $tvp insert end "Hello\n"
#'    $tvp insert end "\n\n"
#' }
#' $tvp configure -borderwidth 10 -relief flat
#' pack $tvp -side top -fill both -expand yes -padx 5 -pady 5
#' bind $tvp <Enter> { focus -force .tvp }
#' ```
#'
# }
catch { rename ::paul::txpopup {} }

::oo::class create ::paul::txpopup {
    variable win
    variable n
    variable options
    variable editmenu
    method txpopup {args} {
        set win [my widget]
        set editmenu $win.editormenu
        array set options [list -toolcommand ""]
        bind $win <Button-3>   [mymethod editMenu]
        bind $win <Control-y>   [mymethod TextRedo]
        my CreateMenu
    }
    method register {w} {
        set win $w
        set editmenu $win.editormenu
        array set options [list -toolcommand ""]
        bind $win <Button-3>   [mymethod editMenu]
        bind $win <Control-y>   [mymethod TextRedo]
        my CreateMenu
    }
    
    method getEditMenu { } {
        if {![winfo exists $editmenu]} {
            my CreateMenu
        }
        return $editmenu
    }
    #[$app getMenu main] insert 2 cascade -label "Edit" -menu [$t getEditMenu] -underline 0
    method UpdateMenu { } {
        set stateundo disabled
        set stateredo disabled
        set state disabled
        if {[$win cget -undo]} {
            if {[$win edit canundo]} {
                set stateundo active
            }
            if {[$win edit canredo]} {
                set stateredo active
            }
        }
        set sel [$win tag ranges sel]
        if {$sel ne ""} {
            set state active
        }
        for {set i 0} {$i < $n} {incr i 1} {
            if {[$editmenu type $i] eq "command"} {
                if {[$editmenu entrycget $i -label] in [list "Cut" "Copy" "Delete"]} {
                    $editmenu entryconfigure $i -state $state
                }
                if {[$editmenu entrycget $i -label] eq "Undo"} {
                    $editmenu entryconfigure $i -state $stateundo
                }
                if {[$editmenu entrycget $i -label] eq "Redo"} {
                    $editmenu entryconfigure $i -state $stateredo
                }

            }
        }
    }
    method CreateMenu {} {
        if {[winfo exists $editmenu]} {
            set n [$editmenu index end]
            my UpdateMenu
        } else {
            set n 0
            catch {destroy $editmenu}
            menu $editmenu -tearoff 0 -postcommand [mymethod UpdateMenu]
            set state active
            if {[$win cget -undo]} {
                incr n
                $editmenu add command -label "Undo" -underline 0 -state $state \
                      -command [mymethod TextUndo] -accelerator Ctrl+z
                incr n
                $editmenu add command -label "Redo" -underline 0 -state $state \
                      -command [mymethod TextRedo] -accelerator Ctrl+y
                $editmenu add separator
            }
            incr n
            $editmenu add command -label "Cut" -underline 2 -state $state \
                  -command [list tk_textCut $win] -accelerator Ctrl+x
            incr n
            $editmenu add command -label "Copy" -underline 0 -state $state \
                  -command [list tk_textCopy $win] -accelerator Ctrl+c
            incr n
            $editmenu add command -label "Paste" -underline 0 \
                  -command [list tk_textPaste $win] -accelerator Ctrl+v
            incr n
            $editmenu add command -label "Delete" -underline 2 -state $state \
                  -command [mymethod DeleteText $win] -accelerator Del
            incr n
            $editmenu add separator
            incr n
            $editmenu add command -label "Select All" -underline 7 \
                  -command [list $win tag add sel 1.0 end] -accelerator Ctrl+/
            if {$options(-toolcommand) ne ""} {
                incr n
                $editmenu add separator
                incr n
                my AddTool
            }
            my UpdateMenu
        }
    }
    method editMenu {} {
        my CreateMenu
        tk_popup $editmenu [winfo pointerx .] [winfo pointery .]
    }
    method TextRedo { } {
        catch {
            $win edit redo
        }
    }
    method TextUndo { } {
        catch {
            $win edit undo
        }
    }
    method DeleteText {w} {
        set cuttexts [selection own]
        if {$cuttexts ne "" } {
            catch {
                $cuttexts delete sel.first sel.last
                selection clear
            }
        }
    }
    method AddTool {} {
        if {$options(-toolcommand) ne ""} {
            $editmenu add command -label "Tool" -underline 0 \
                  -command $options(-toolcommand) -accelerator Ctrl+t
            incr n
        }
    }



}

#' 
#' <a name="txtemplate"> </a>
#' *pathName mixin* **txtemplate** *?-option value ...?*
#' 
#' > Creates and configures the mixin *paul::txtemplate* for a text editor 
#'   providing a file template menu popup for a *tkoo::text* object using the Tk window 
#'   id _pathName_ and the given *options*. 
#' 
#' > The text widget then text insertion by using the files in a given folder
#'   as text snippets, files can be as well placed within subdirectories of this
#'   main folder creating additional submenus.
#'   see below for an example.
#'
#' > The following options are available:
#'
#' > - *-templatedir* *directory* - the root directory of all template files, 
#'     defaults to the template folder of the package directory
#'   - *-keybinding* *keybinding* - the key binding to show the menu, 
#'     defaults to Control-Button-3, so mouse right click with Control key 
#'     pressed should popup the template menu within the text widget
#'
#' > The following public method is available:
#' 
#' > - *getTemplateMenu* - returns the path to the template menu, this can be used to
#'     embed the menu into a sub menu of the main menu bar
#'   - *templateInsert* *filename* - inserts the given filename at the current
#'     cursor position, this function is usually called via the appropriate menu entry
#'   - *templateMenu* - show the popup menu, per default the Ctrl-Button-3 key is bound to display the popup
#'   - *templateMenuRefresh* - refreshes the menu, useful if you add or remove
#'     files with your template directory
#' 
#' > Example:
#' 
#' > 
#' ```{.tcl eval=true}
#' # demo: txtemplate
#' set tvt [tkoo::text .tvt -undo true]
#' $tvt mixin paul::txtemplate -keybinding Control-Button-1
#' $tvt insert end "\nHint\n\nPress Control + right mouse click\n and see the"
#' $tvt insert end "popup menu with template files which can be inserted at\n"
#' $tvt insert end "the current cursor position!\n\n"
#' $tvt configure -borderwidth 10 -relief flat 
#' pack $tvt -side top -fill both -expand yes -padx 5 -pady 5
#' ```
#'
catch { rename ::paul::txtemplate {} }

::oo::class create ::paul::txtemplate {
    variable win
    variable templatemenu
    method txtemplate {args} {
        set win [my widget]
        set templatemenu $win.templatemenu
        my option -templatedir [file join $::paul::packagefolder templates]
        my option -keybinding Control-Button-3
        my configure {*}$args
        set key [my cget -keybinding]
        bind $win <$key> [mymethod templateMenu]
        my CreateTemplateMenu
    }
    method getTemplateMenu { } {
        if {![winfo exists $templatemenu]} {
            my CreateTemplateMenu
        }
        return $templatemenu
    }
    method CreateTemplateMenu {} {
        if {[winfo exists $templatemenu]} {
            return
        } else {
            catch {destroy $templatemenu}
            menu $templatemenu -tearoff 0;# -postcommand [mymethod UpdateMenu]
            foreach dir [glob -nocomplain -types d -directory [my cget -templatedir] *] {
                set d [file tail $dir]
                menu $templatemenu.$d -tearoff 0
                set mnu $templatemenu.$d
                $templatemenu add cascade -menu $mnu -label $d -underline 0
                foreach file [glob -nocomplain -types f -directory ${dir} {*.*[a-z]}] {
                    $mnu add command -label [file tail $file] -underline 0 -command [mymethod templateInsert $file]
                }
            }
            foreach file [glob -nocomplain -types f [my cget -templatedir]*] {
                $templatemenu add command -label [file tail $file] -underline 0 -command [mymethod templateInsert $file]
            }
            $templatemenu add command -label "Refresh Menu" -underline 0 -command [mymethod templateMenuRefresh]
        }
    }
    method templateInsert {filename} {
        if {[catch {open $filename r} infh]} {
            return -code error "Cannot open $filename: $infh"
        } else {
            set cnt [read $infh]
            close $infh
            $win insert current $cnt
        }
    }
    method templateMenu {} {
        my CreateTemplateMenu
        tk_popup $templatemenu [winfo pointerx .] [winfo pointery .]
    }
    method templateMenuRefresh {} {
        destroy $templatemenu
        my CreateTemplateMenu
    }
}

#' 
#' <a name="txsplittext"> </a>
#' *pathName mixin* **txsplittext** *?-option value ...?*
#' 
#' > Creates and configures the mixin *paul::txsplittext* for a text editor 
#'   providing window splitting functionality for a *tkoo::text* object using the Tk window 
#'   id _pathName_ and the given *options*. 
#' 
#' > The text widget can be split into two views using the Tk peer text widget facility.
#'   The user can split the window vertically or horizontally by pressing
#'   <Control-x> and thereafter either the key 2 (vertical split) or 3 (horizontal split).
#'   Splitting can be undone by pressing <Control-x> and thereafter the key 1.
#'   Both views show the same content and editing in one view updates the other immediately.
#'
#' > The following options are available:
#'
#' > - _-splitorientation_ _value_ - the initial orientation for splitting, 
#'     can be either _vertical_ or _horizontal_, default: _vertical_
#'
#' > The following public method is available:
#' 
#' > - _txsplittext_ _?args?_ - initialize the split text mixin, the following arguments are supported:
#'     - _-splitorientation_ _value_ - the initial orientation for splitting
#'   - _splitText_ _orient_ - split the view, orient can be _vertical_, _horizontal_ or _none_ to undo splitting
#'
#' > Key bindings:
#' 
#' > - _Control-x 1_ - undo splitting (show single view)
#'   - _Control-x 2_ - split the view vertically (side by side)
#'   - _Control-x 3_ - split the view horizontally (top and bottom)
#'
#' > Example:
#' 
#' > 
#' ```{.tcl eval=true}
#' # demo: txsplittext
#' package require paul
#' set txt [tkoo::text .txts -background salmon -undo true]
#' oo::objdefine $txt mixin paul::txsplittext
#' $txt txsplittext
#' $txt insert end "# Split Text Example\n\n"
#' $txt insert end "This text widget can be split into two views.\n\n"
#' $txt insert end "Try pressing:\n"
#' $txt insert end "  * Control-x 2  for vertical split\n"
#' $txt insert end "  * Control-x 3  for horizontal split\n"
#' $txt insert end "  * Control-x 1  to undo splitting\n\n"
#' $txt insert end "Both views show the same content and are synchronized.\n"
#' foreach col [list A B C] {
#'    $txt insert  end "\n## Section $col\n\nSome text for section $col.\n\n"
#' }
#' $txt configure -borderwidth 5 -relief flat
#' ```
#'

catch { rename ::paul::txsplittext {} }
::oo::class create ::paul::txsplittext {
    variable win
    variable peer
    variable pw
    variable pframe
    variable textframe
    method txsplittext {args} {
        set win [my widget]
        set peer ""
        set pw ""
        set pframe ""
        set textframe ""
        array set sopts [list -splitorientation vertical]
        foreach {key val} $args {
            set sopts($key) $val
        }
        set parent [winfo parent $win]
        if {$parent eq "."} {
            set pwname .[winfo name $win]_pw
        } else {
            set pwname ${parent}.pw_[winfo name $win]
        }
        set textframe $pwname.textfr
        set pw [panedwindow $pwname -opaqueresize true]
        ttk::frame $textframe
        $pw add $textframe
        set mgr [winfo manager $win]
        if {$mgr eq "pack"} {
            set info [pack configure $win]
            pack $win -in $textframe {*}$info
            pack $pw {*}$info
        } elseif {$mgr eq "grid"} {
            set info [grid configure $win]
            grid $win -in $textframe {*}$info
            grid $pw {*}$info
        } else {
            pack $win -in $textframe -fill both -expand yes
            pack $pw -fill both -expand yes
        }
        bind $win <Control-x><Key-1> "[mymethod splitText none]; break"
        bind $win <Control-x><Key-2> "[mymethod splitText vertical]; break"
        bind $win <Control-x><Key-3> "[mymethod splitText horizontal]; break"
    }
    method splitText {orient} {
        if {$orient eq "none"} {
            if {$pw ne "" && [llength [$pw panes]] == 2} {
                $pw forget $pframe
                destroy $pframe
                set peer ""
                set pframe ""
            }
        } else {
            if {$peer eq ""} {
                set pframe [ttk::frame $pw.pframe]
                set peer [$win peer create $pframe.text]
                pack $peer -fill both -expand yes
            }
            $pw configure -orient $orient
            if {[llength [$pw panes]] == 1} {
                $pw add $pframe
            }
        }
    }
}


#'
#' <a name="txunicode"></a>**paul::txunicode** -  *oo::objdefine pathName mixin paul::txunicode*
#' 
#' > Adds the capability to enter Unicode symbols to an existing *tkoo::text* widget, which is a wrapper for the *tk::text* widget using the Tk window id _pathName_ .
#' If the user presses the default Keystroke Control-u he/she can enter after typing the four Unicode numbers
#' Unicode characters.
#' Based on code in the Wiki page https://wiki.tcl-lang.org/page/Entering+Unicode+characters+in+a+widget
#'
#' > Example:
#' 
#' > 
#' ```{.tcl eval=true}
#' package require paul
#' set txt [tkoo::text .txtu -background grey80 -font "Courier 18"]
#' $txt insert  end "Press Ctrl-Shift-u and then thereafter 4 numbers like 2602\n\n"
#' oo::objdefine $txt mixin paul::txunicode
#' $txt unicode Control-Key-U
#' pack $txt -side top -fill both -expand yes
#' ```
#' 
namespace eval ::paul::unicode { 
    variable uc_keys
}

proc ::paul::unicode::enable_unicode_entry {widget} {
    variable uc_keys
    set uc_keys($widget) {}
}

proc ::paul::unicode::disable_unicode_entry {widget} {
    variable uc_keys
    unset -nocomplain uc_keys($widget)
}
proc ::paul::unicode::handle_uc_key {widget key} {
    variable uc_keys
    if {![info exists uc_keys($widget)]} {
        return
    }
    upvar 0 uc_keys($widget) keys
    switch -glob -- [string toupper $key] {
        {[0-9A-F]} {
            append keys $key
            if {[string length $keys] >= 4} {
                $widget insert insert [subst \\u$keys]
                disable_unicode_entry $widget
            }
            return -code break
        }
        default {
            $widget insert insert $keys
            disable_unicode_entry $widget
        }
    }
}

catch { rename ::paul::txunicode {} }
::oo::class create ::paul::txunicode {
    method unicode {{keypress Control-Key-u}} {
        set w [my widget]
        bindtags $w [list $w UnicodeEntry Text . all]
        bind UnicodeEntry <$keypress> [list ::paul::unicode::enable_unicode_entry %W]
        bind UnicodeEntry <Key> [list ::paul::unicode::handle_uc_key %W %A]
    }
}


#' ## <a name='see'></a> SEE ALSO
#'
#' - [oowidgets](../oowidgets/oowidgets.html)
#' - [paul::basegui.tcl](basegui.html)
#'
#' ## <a name='authors'></a> AUTHOR
#'
#' The **paul::tx** mixins were assembled together by Detlef Groth, University of Potsdam, Germany.
#' A lot of code was taken from the [Tclers Wiki](https://wiki.tcl-lang.org/)
#' and made usable in real applications
#' by myself by reorganizing the code and fixing possible issues.
#'
#' ## <a name='copyright'></a>COPYRIGHT
#'
#' Copyright (c) 2021-2026  Detlef Groth, E-mail: dgroth(at)uni(minus)potsdam(dot)de
#' 
#' ## <a name='license'></a>LICENSE 
#'
#' ```{.tcl eval=true id="license" echo=false}
#' include LICENSE
#' ```

if {false} {
    package require Tk
    text .top
    .top insert end "Hello this is a new\n"
    .top insert end "World!\n"
    .top tag configure hello -foreground #1166ff
    pack .top
    ForText .top -regexp -nocase "^Hell.+" 1.0 end {
        .top tag add hello matchStart matchEnd
    }
    set hello true
    vwait ::hello
}

if {[info exists argv0] && $argv0 eq [info script] && [regexp txmixins $argv0]} {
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
        puts "     The paul::txmixins class for Tcl"
        puts "    -------------------------------------\n"
        puts "Copyright (c) 2019-2026  Detlef Groth, E-mail: detlef(at)dgroth(dot)de\n"
        puts "License: BSD - License see manual page"
        puts "\nThe paul::txmixins class provides widget"
        puts "                   mixins to be added to the default tk::text widget."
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
