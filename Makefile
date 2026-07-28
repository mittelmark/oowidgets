TCLSH=tclsh
TCLLIB=https://raw.githubusercontent.com/tcltk/tcllib/refs/heads/master/modules
.PHONY: inifile
default:
	#pandoc tutorial.md -o tutorial.html --filter pantcl -s --toc
	tmdoc tutorial.md - | mndoc - tutorial.html --css tmdoc.css
	#htmlark tutorial.html -o temp.html
	#mv temp.html tutorial.html
manual:
	mndoc oowidgets/oowidgets.tcl temp.tmd && tmdoc temp.tmd - | mndoc - oowidgets/oowidgets.html --css tmdoc.css

paul-manual:
	#mndoc paul/header.md paul/header.html
	mndoc paul/basegui.tcl temp.tmd && tmdoc temp.tmd - | mndoc - paul/basegui.html --css tmdoc.css
	mndoc paul/cbmixins.tcl temp.tmd && tmdoc temp.tmd - | mndoc - paul/cbmixins.html --css tmdoc.css
	mndoc paul/dlabel.tcl temp.tmd && tmdoc temp.tmd - | mndoc - paul/dlabel.html --css tmdoc.css
	mndoc paul/history.tcl temp.tmd && tmdoc temp.tmd - | mndoc - paul/history.html --css tmdoc.css
	mndoc paul/htext.tcl temp.tmd && tmdoc temp.tmd - | mndoc - paul/htext.html --css tmdoc.css
	mndoc paul/imedit.tcl temp.tmd && tmdoc temp.tmd - | mndoc - paul/imedit.html --css tmdoc.css
	mndoc paul/labentry.tcl temp.tmd && tmdoc temp.tmd - | mndoc - paul/labentry.html --css tmdoc.css
	mndoc paul/rotext.tcl temp.tmd && tmdoc temp.tmd - | mndoc - paul/rotext.html --css tmdoc.css
	mndoc paul/notebook.tcl temp.tmd && tmdoc temp.tmd - | mndoc - paul/notebook.html --css tmdoc.css
	mndoc paul/splittext.tcl temp.tmd && tmdoc temp.tmd - | mndoc - paul/splittext.html --css tmdoc.css
	mndoc paul/statusbar.tcl temp.tmd && tmdoc temp.tmd - | mndoc - paul/statusbar.html --css tmdoc.css
	mndoc paul/tvmixins.tcl temp.tmd && tmdoc temp.tmd - | mndoc - paul/tvmixins.html --css tmdoc.css
	mndoc paul/txmixins.tcl temp.tmd && tmdoc temp.tmd - | mndoc - paul/txmixins.html --css tmdoc.css

paul-demo:
	TCLLIBPATH=. $(TCLSH) paul/basegui.tcl --demo
	TCLLIBPATH=. $(TCLSH) paul/cbmixins.tcl --demo
	TCLLIBPATH=. $(TCLSH) paul/dlabel.tcl --demo
	TCLLIBPATH=. $(TCLSH) paul/history.tcl --demo
	TCLLIBPATH=. $(TCLSH) paul/htext.tcl --demo
	TCLLIBPATH=. $(TCLSH) paul/imedit.tcl --demo
	TCLLIBPATH=. $(TCLSH) paul/labentry.tcl --demo
	TCLLIBPATH=. $(TCLSH) paul/notebook.tcl --demo
	TCLLIBPATH=. $(TCLSH) paul/rotext.tcl --demo
	TCLLIBPATH=. $(TCLSH) paul/splittext.tcl --demo
	TCLLIBPATH=. $(TCLSH) paul/statusbar.tcl --demo
	TCLLIBPATH=. $(TCLSH) paul/tvmixins.tcl --demo
	TCLLIBPATH=. $(TCLSH) paul/txmixins.tcl --demo
test:
	TCLLIBPATH=. $(TCLSH) tests/all.tcl
record:
	byzanz-record --delay 4 --duration=13 --x=860 --y=40 --width=1065 \
		--height=720 out.gif &  pandoc tutorial.md \
		-o tutorial.html --filter pantcl -s

inifile:
	if [ ! -d $@ ] ; then mkdir -p $@ ;fi
	for file in ini.tcl pkgIndex.tcl; do \
		if [ ! -f $@/$$file ]; then \
			wget -q $(TCLLIB)/$@/$$file -O $@/$$file; \
		fi \
	done

