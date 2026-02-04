package tree_sitter_ctrl_test

import (
	"testing"

	tree_sitter "github.com/tree-sitter/go-tree-sitter"
	tree_sitter_ctrl "github.com/ddzibela/tree-sitter-ctrl/bindings/go"
)

func TestCanLoadGrammar(t *testing.T) {
	language := tree_sitter.NewLanguage(tree_sitter_ctrl.Language())
	if language == nil {
		t.Errorf("Error loading Control grammar")
	}
}
