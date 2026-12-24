package tree_sitter_luau_test

import (
	"testing"

	tree_sitter_luau "github.com/0hirume/tree-sitter-luau/bindings/go"
	tree_sitter "github.com/tree-sitter/go-tree-sitter"
)

func TestCanLoadGrammar(t *testing.T) {
	parser := tree_sitter.NewParser()
	defer parser.Close()

	language := tree_sitter.NewLanguage(tree_sitter_luau.Language())
	if err := parser.SetLanguage(language); err != nil {
		t.Errorf("Error loading Luau grammar: %v", err)
	}
}
