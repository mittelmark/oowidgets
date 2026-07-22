#!/usr/bin/env tclsh
package require paul
package provide tmedit 0.0.1
package require inifile

namespace eval ::tmedit { 
    variable tmedit
    variable lastdir 
    variable lastfiles
    variable types
    variable ini
    variable inifile
    variable txt
    variable tout
    if {[info exists ::env(HOME)]} {
        set inifolder [file join $::env(HOME) .config tmedit]
    } else {
        set inifolder [file join $::env(HOMEDIR) .config tmedit]
    }
    if {![file isdirectory $inifolder]} {
        file mkdir $inifolder
    }
    set inifile [file join $::env(HOME) .config tmedit tmedit.ini]
    if {[file exists $inifile]} {
        set ini [ini::open $inifile]
    } else {
        if {[file isdirectory [file join $::env(HOME) .config tmedit]]} {
            file mkdir [file join $::env(HOME) .config tmedit]
            set out [open [file join $::env(HOME) .config tmedit tmedit.ini] w 0600]
            puts $out ""
            close $out
        }
        set ini [ini::open $inifile]
    }
    set tmedit [info script]
    set lastdir [pwd]
    set types {
        {{Markdown Files}     {.Md .MD .md}}
        {{R-Markdown Files}   {.Rmd .Tmd .rmd .tmd}}
        {{Python Files}       {.py}  }
        {{R Files}            {.R .r}}
        {{Text Files}         {.txt} }
        {{All Files}          *      }
    }
    set lastfiles [list]
    
    set sections [ini::sections $ini]
    if {"LAST" in $sections} {
        set lastdir [file dirname [ini::value $ini LAST FILE1 [file join [pwd] test.txt]]]
        for {set i 1} {$i < 11} {incr i 1} {
            if {[ini::exists $ini LAST FILE$i]} {
                set file [ini::value $ini LAST FILE$i]
                if {$file ne "" && [file exists $file]} {
                    lappend lastfiles $file
                }
            }
        }
    }
}
proc ::tmedit::file_changed {} {
    variable txt
    set file [$txt file_get]
    $txt configure -filename $file
    $tout configure -filename $file
    $tout loadOutline $filename
    wm title . "TMEdit - [file tail $file]"
}
proc ::tmedit::usage {app} {
    if {[file tail $app] eq "tclmain"} {
        set app "tclmain -m tmedit ?FILENAME?"
    }
    puts "  Usage: $app ?--help? ?FILENAME??"
    puts "\n  Example: $app report.Rmd"
    destroy .
    exit 0
}
proc ::tmedit::help {app argv} {
    puts "TMEdit - R Markdown Code Editor - Detlef Groth, University of Potsdam"
    puts "---------------------------------------------------------------"
    puts "\n  Example showcase application for object oriented programming"
    puts "  demonstrating the creation and use of megawidgets using the"
    puts "  oowidgets and paul packages: "
    puts "  See https://github.com/mittelmark/oowidgets\n"
    usage $app
}
proc ::tmedit::exit {} {
    variable ini
    variable txt
    set lastfiles [$txt file_recent]
    set i 0
    foreach file $lastfiles {
        incr i
        ::ini::set $ini LAST FILE$i $file
    }
    ::ini::commit $ini
    ::ini::close $ini
}
proc ::tmedit::goto_line {fname line} {
    variable txt
    set t $txt
    set idx "${line}.0"
    $t mark set insert $idx        ; # move cursor
    $t see $idx                    ; # scroll so idx is visible
    $t yview [lindex [$t yview] 0] ; # optional: keeps view consistent
    focus -force $t
    puts "$fname $line"
}
proc ::tmedit::gui {args} { 
    variable txt
    variable tout
    variable lastfiles
    set app [::paul::basegui new -style clam -onexit ::tmedit::exit]
    $app fontSizeBind ;# for Ctrl-plus / Ctrl-minus for fontsize"
    array set opts [list -filename ""]
    array set opts $args
    set f [$app getFrame]
    set pw [ttk::panedwindow $f.pw -orient horizontal]
    set ftext [ttk::frame $pw.f1]
    set ftout [ttk::frame $pw.f2]
    set txt [tkoo::text $ftext.ie]
    $app autoscroll $txt
    $txt mixin -append paul::txpopup
    $txt mixin -append paul::txtemplate
    $txt mixin -append paul::txfileproc
    $txt txpopup
    $txt txtemplate    
    $txt txfileproc -filetypes $::tmedit::types
    set tout [tkoo::treeview $ftout.tv]
    $app autoscroll $tout
    $tout mixin -append ::paul::tvoutliner
    $tout tvoutliner -browsecmd ::tmedit::goto_line
    $pw add $ftout
    $pw add $ftext
    pack $pw -side left -fill both -expand true -padx 5 -pady 5
    
    #$txt fileproc -filetypes $::lisi::types
    set mfile [$app getMenu File]
    $mfile insert 0 command -command [list $txt file_new] -label "New" -underline 0
    $mfile insert 1 separator
    $mfile insert 2 command -command [list $txt file_open] -label "Open ..." -underline 0
    $mfile insert 3 separator    
    $mfile insert 4 command -command [list $txt file_save] -label "Save" -underline 0
    $mfile insert 5 command -command [list $txt file_save_as] -label "Save As ..." -underline 1    
    $mfile insert 6 separator
    $mfile insert 7 cascade -label "Recent Files ..." -menu [$txt getFileRecentMenu] -underline 0
    [$app getMenu main] insert 2 cascade -label "Edit" -menu [$txt getEditMenu] -underline 0
    [$app getMenu main] insert 3 cascade -label "Templates" -menu [$txt getTemplateMenu] -underline 0    
    set mhelp [$app getMenu "Help"]
    $mhelp insert 0 command -command ::tmeedit::gui_help -label "Help" -underline 0
    $app addStatusBar
    if {$opts(-filename) eq ""} {
        set content "## Header\n"
        $txt insert 1.0 $content
    } else {
        $txt file_open $opts(-filename)
        $tout configure -filename $opts(-filename)
        $tout loadOutline $opts(-filename)
    }
    wm title . "TMEdit - $opts(-filename)"
    bind all <<FileChanged>> ::tmedit::file_changed
    $txt file_recent $lastfiles
}
proc ::tmedit::gui_help {{topic ""}} {
    variable tmedit
    if {[winfo exists .help]} {
        wm deiconify .help
    } else {
        toplevel .help
        wm title .help "Lisi - Help"
        paul::htext .help.ht
        .help.ht file_read [file join [file rootname ${tmedit}].md]
        pack .help.ht -side top -fill both -expand true
        pack [ttk::button .help.btn -text Dismiss -command [list destroy .help]] \
              -side top -fill x -expand false -padx 20 -pady 10
    }
    if {$topic ne ""} {
        .help.ht show $topic
    }
}
proc ::tmedit::main {argv} {
    variable defaults
    if {[llength $argv] == 0} {
        gui
        return
    }
    if {[lsearch $argv --help] > -1} {
        help $::argv0 $argv
        return
    }
    set filename [lindex $argv 0]
    if {![file exists $filename]} {
        puts "Error: File '$filename' does not exists!"
        usage $::argv0
    }
    if {![winfo exists .f]} {
        gui -filename $filename
        ## \u262F Yin Yang
        wm title . "Lisi - graphics made easy"
    }
}
if {[info exists argv0] && $argv0 eq [info script]} {
    if {[lsearch -regex $argv {(-h|--help)}] > -1} {
        ::tmedit::help $argv0 $argv
    } else {
        ::tmedit::main $argv
    }
}
 


