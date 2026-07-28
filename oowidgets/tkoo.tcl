package require oowidgets
package provide tkoo 0.6.0
namespace eval ::tkoo { }
oowidgets::widget ::tkoo::Button {
    constructor {path args} {
        my install ttk::button $path
        my configure {*}$args
    }
}
oowidgets::widget ::tkoo::Canvas {
    constructor {path args} {
        my install tk::canvas $path
        my configure {*}$args
    }
}

oowidgets::widget ::tkoo::CheckButton {
    constructor {path args} {
        my install ttk::checkbutton $path
        my configure {*}$args
    }
}
oowidgets::widget ::tkoo::ComboBox {
    constructor {path args} {
        my install ttk::combobox $path
        my configure {*}$args
    }
}
oowidgets::widget ::tkoo::Entry {
    constructor {path args} {
        my install ttk::entry $path
        my configure {*}$args
    }
}
oowidgets::widget ::tkoo::Frame {
    constructor {path args} {
        my install ttk::frame $path
        my configure {*}$args
    }
}

oowidgets::widget ::tkoo::Label {
    constructor {path args} {
        my install ttk::label $path
        my configure {*}$args
    }
}

oowidgets::widget ::tkoo::LabelFrame {
    constructor {path args} {
        my install ttk::labelframe $path
        my configure {*}$args
    }
}

oowidgets::widget ::tkoo::ListBox {
    constructor {path args} {
        my install tk::listbox $path
        my configure {*}$args
    }
}

oowidgets::widget ::tkoo::Menu {
    constructor {path args} {
        my install tk::menu $path
        my configure {*}$args
    }
}

oowidgets::widget ::tkoo::MenuButton {
    constructor {path args} {
        my install ttk::menubutton $path
        my configure {*}$args
    }
}

oowidgets::widget ::tkoo::NoteBook {
    constructor {path args} {
        my install ttk::notebook $path
        my configure {*}$args
    }
}

oowidgets::widget ::tkoo::PanedWindow {
    constructor {path args} {
        my install ttk::panedwindow $path
        my configure {*}$args
    }
}
oowidgets::widget ::tkoo::ProgessBar {
    constructor {path args} {
        my install ttk::progressbar $path
        my configure {*}$args
    }
}

oowidgets::widget ::tkoo::RadioButton {
    constructor {path args} {
        my install ttk::radiobutton $path
        my configure {*}$args
    }
}

oowidgets::widget ::tkoo::Scale {
    constructor {path args} {
        my install ttk::scale $path
        my configure {*}$args
    }
}

oowidgets::widget ::tkoo::ScrollBar {
    constructor {path args} {
        my install ttk::scrollbar $path
        my configure {*}$args
    }
}


oowidgets::widget ::tkoo::Separator {
    constructor {path args} {
        my install ttk::separator $path
        my configure {*}$args
    }
}

oowidgets::widget ::tkoo::SizeGrip {
    constructor {path args} {
        my install ttk::sizegrip $path
        my configure {*}$args
    }
}

oowidgets::widget ::tkoo::SpinBox {
    constructor {path args} {
        my install ttk::spinbox $path
        my configure {*}$args
    }
}

oowidgets::widget ::tkoo::Text {
    constructor {path args} {
        variable widget
        variable widgetpath
        variable parentOptions
        variable peers
        variable peerMixins
        variable _mixinInitCalls
        set peers [list]
        set peerMixins [list]
        set _mixinInitCalls [list]
        set widgetpath $path
        set widget ${path}_
        if {[winfo exists $path]} {
            rename $path $widget
            foreach opts [$widget configure] {
                set opt [lindex $opts 0]
                set val [lindex $opts end]
                set parentOptions($opt) $val
            }
        } else {
            my install tk::text $path
        }
        my configure {*}$args
    }

    method peer {args} {
        variable widget
        variable peers
        variable peerMixins
        variable _mixinInitCalls
        if {[lindex $args 0] eq "create" && [llength $args] >= 2} {
            set peerPath [lindex $args 1]
            $widget peer create {*}[lrange $args 1 end]
            ::tkoo::text $peerPath
            lappend peers $peerPath
            foreach mx $peerMixins {
                catch {$peerPath mixin {*}$mx}
            }
            foreach _call $_mixinInitCalls {
                set _method [lindex $_call 0]
                set _initargs [lrange $_call 1 end]
                catch {$peerPath $_method {*}$_initargs}
            }
            return $peerPath
        }
        return [$widget peer {*}$args]
    }

    method mixin {args} {
        variable peers
        variable peerMixins
        set result [next {*}$args]
        lappend peerMixins $args
        foreach p $peers {
            if {[winfo exists $p]} {
                catch {$p mixin {*}$args}
            }
        }
        return $result
    }

    method mixinInit {method args} {
        variable peers
        variable _mixinInitCalls
        lappend _mixinInitCalls [concat [list $method] $args]
        set result [my $method {*}$args]
        foreach p $peers {
            if {[winfo exists $p]} {
                catch {$p $method {*}$args}
            }
        }
        return $result
    }
}

oowidgets::widget ::tkoo::TreeView {
    constructor {path args} {
        my install ttk::treeview $path
        my configure {*}$args
    }
}


