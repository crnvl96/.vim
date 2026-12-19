package main

import (
	"github.com/Shougo/goda-fi-ext/ext/column/filename"
	"github.com/Shougo/goda-fi-ext/ext/filter/converterhldir"
	"github.com/Shougo/goda-fi-ext/ext/filter/matcherhidden"
	"github.com/Shougo/goda-fi-ext/ext/filter/matchersubstring"
	"github.com/Shougo/goda-fi-ext/ext/filter/sorteralpha"
	"github.com/Shougo/goda-fi-ext/ext/filter/sortermtime"
	kindfile "github.com/Shougo/goda-fi-ext/ext/kind/file"
	kindword "github.com/Shougo/goda-fi-ext/ext/kind/word"
	"github.com/Shougo/goda-fi-ext/ext/source/app"
	"github.com/Shougo/goda-fi-ext/ext/source/buffer"
	"github.com/Shougo/goda-fi-ext/ext/source/file"
	"github.com/Shougo/goda-fi-ext/ext/source/fileold"
	"github.com/Shougo/goda-fi-ext/ext/source/filerec"
	"github.com/Shougo/goda-fi-ext/ext/source/register"
	"github.com/Shougo/goda-fi-ext/ext/source/rg"
	"github.com/Shougo/goda-fi-ui-ff.vim/ui/ff"
	"github.com/Shougo/goda-fi-ui-filer.vim/ui/filer"
	"github.com/Shougo/goda-fi.vim/fi"
)

func boolp(b bool) *bool { return &b }

func main() {
	b := fi.New()
	b.AddUI(ff.New(ff.Params{}))
	b.AddUI(filer.New(filer.Params{}))
	// Sources
	b.AddSource(filerec.New(filerec.Params{}))
	b.AddSource(file.New(file.Params{}))
	b.AddSource(rg.New(rg.DefaultParams()))      // grep, live: volatile (gathers on the input)
	b.AddSource(buffer.New())                    // open listed buffers
	b.AddSource(fileold.New())                   // v:oldfiles
	b.AddSource(register.New(register.Params{ClipboardHistory: 100}))
	b.AddSource(app.New())                     // desktop application launcher (gio/xdg-open)
	// Filters
	b.AddFilter(matchersubstring.New(matchersubstring.Params{}))
	b.AddFilter(matcherhidden.New())
	b.AddFilter(sorteralpha.New())
	b.AddFilter(sortermtime.New())
	b.AddFilter(converterhldir.New(converterhldir.Params{}))
	// Kinds
	b.AddKind(kindfile.New(kindfile.Params{}))
	b.AddKind(kindword.New())                    // registers and other plain words
	// Columns
	b.AddColumn(filename.New(filename.Params{}))
	b.PatchGlobal(fi.Options{
		UI: "ff",
		SourceOptions: map[string]fi.SourceOptions{
			"_": {Matchers: []string{"matchersubstring"}},
			"filerec": {
				Matchers:   []string{"matcherhidden", "matchersubstring"},
				Sorters:    []string{"sorteralpha"},
				Converters: []string{"converterhldir"},
			},
			"file": {
				Converters: []string{"converterhldir"},
			},
			"fileold": {
				Matchers:   []string{"matcherhidden", "matchersubstring"},
				Converters: []string{"converterhldir"},
			},
			"rg": {
				Volatile:   boolp(true),
				Matchers:   []string{}, // the gathering is the filter; substring-matching regex results would empty the list
				Converters: []string{"converterhldir"},
			},
		},
		KindOptions: map[string]fi.KindOptions{
			"file": {DefaultAction: "open"},
			"word": {DefaultAction: "insert"},
		},
	})
	// The "apps" session: a freedesktop app launcher. Enter launches the
	// desktop entry with gio (not "edit" the .desktop file).
	b.PatchLocal("apps", fi.Options{
		Sources: fi.Sources("app"),
		SourceOptions: map[string]fi.SourceOptions{
			"app": {DefaultAction: "executeSystem"},
		},
		ActionParams: map[string]fi.Params{
			"executeSystem": {"method": "gio"},
		},
	})
	// The "filer" session: a file manager. Directories first, sorted by name,
	// and narrow (cd into a directory) keeps the filer window open.
	b.PatchLocal("filer", fi.Options{
		UI: "filer",
		UIParams: map[string]fi.Params{
			"filer": {"sort": "filename", "sortTreesFirst": true},
		},
		ActionOptions: map[string]fi.ActionOptions{
			"narrow": {Quit: boolp(false)},
		},
	})
	b.Main()
}
