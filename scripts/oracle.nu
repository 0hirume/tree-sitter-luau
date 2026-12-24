use std/assert

const ROOT: string = path self | path dirname | path dirname
const REFERENCE: string = $ROOT | path join test oracle reference
const SOURCES: string = $REFERENCE | path join sources
const LIMIT: int = 200
const IDENTIFIER: string = '\(identifier \[(?<row>\d+), (?<column>\d+)\] - \[(?<end_row>\d+), (?<end_column>\d+)\]\)'
const FIELD: string = '^(?<tag>input|mutation|rejected|name|token Name) (?<value>.*)$'
const TREE: string = '(?s)\(source_file (?<tree>.*?)(?=\(source_file |\z)'

const CONTEXT_SENSITIVE_CHECKS: list<string> = [
    "Cannot duplicate attribute '"
    "Class properties cannot start with '__'"
    "Classes cannot define '.+' as a metamethod"
    "Cannot use '.+' as a method name"
    "Cannot use '\\.\\.\\.' outside of a vararg function"
    "Duplicate class member '"
    "Duplicate exported identifier '"
    "Exceeded the maximum of \\d+ private"
    "Exporting values is not compatible with top-level return"
    "Missing initializer in const declaration"
    "Private class properties (?:must begin|cannot start) with"
    "Public class properties cannot begin with '_'"
    'String literal contains malformed escape sequence or \\\\0'
    "Type function cannot (?:reference|assign to) outer local '"
    "Variable '.+' is constant and may not be reassigned"
    "(?:break|continue) statement must be inside a loop"
]

def fields [tag: string]: record -> list<string> {
    get --optional $tag | get --optional value | default []
}

def entries []: nothing -> list<record> {
    [files snippets]
    | each {|set|
        open --raw ($REFERENCE | path join $"($set).txt")
        | split row "\nend\n"
        | where ($it | str trim | is-not-empty)
        | each {|record|
            let rows: list<string> = $record | lines
            let tagged: record = $rows | parse --regex $FIELD | group-by tag
            let names: list<string> = $tagged | fields name
            let tokens: list<string> = $tagged | fields "token Name"

            {
                name: ($tagged | fields input | first)
                mutation: ($tagged | fields mutation)
                accepted: ("accepted" in $rows)
                rejection: ($tagged | fields rejected | str join)
                identifiers: ($tokens | where $it in $names)
                keywords: ($tokens | where $it not-in $names)
            }
          }
    }
    | flatten
}

def parse-trees [--summary]: list<string> -> string {
    let paths: string = $in | str join (char newline)
    let manifest: path = mktemp
    $paths | save --raw --force $manifest

    let options: list<string> = if $summary { [--quiet --json-summary] } else { [] }

    let result: record = (
        tree-sitter parse --config-path ($ROOT | path join test config.json) --grammar-path $ROOT --scope source.luau --paths $manifest ...$options
        | complete
    )

    rm $manifest

    if $result.exit_code not-in [0 1] {
        error make {msg: $"tree-sitter parse failed: ($result.stderr)"}
    }

    $result.stdout
}

def report [kind: string]: list<string> -> bool {
    let failures: list<string> = $in

    if ($failures | is-not-empty) {
        print --stderr $"($failures | length) ($kind) disagreements with Luau:"
        print --stderr ($failures | first $LIMIT | str join (char newline))
    }

    $failures | is-empty
}

def main []: nothing -> nothing {
    $env.CC = "clang"

    assert ($REFERENCE | path exists) "Oracle submodule is missing; run `git submodule update --init --checkout`"

    let directory: path = mktemp --directory
    let inputs: list<record> = entries

    let paths: list<string> = $inputs | each {|input|
        if ($input.mutation | is-empty) {
            $SOURCES | path join $input.name
        } else {
            let mutation: record = $input.mutation | first | parse "{base} {operation} {begin} {end}" | first
            let base: binary = open --raw ($SOURCES | path join $mutation.base) | into binary
            let begin: int = $mutation.begin | into int
            let end: int = $mutation.end | into int
            let head: binary = $base | bytes at ..<$begin
            let middle: binary = $base | bytes at $begin..<$end
            let tail: binary = $base | bytes at $end..
            let target: path = $directory | path join $"($input.name | str replace --all --regex '[/#.]' _).luau"

            if $mutation.operation == delete {
                bytes build $head $tail
            } else {
                bytes build $head $middle $middle $tail
            }
            | save --raw --force $target

            $target
        }
    }

    let summaries: list<record> = (
        $paths
        | parse-trees --summary
        | lines
        | skip until {|line| $line == "{" }
        | str join (char newline)
        | from json
        | get parse_summaries
    )

    assert (($summaries | length) == ($inputs | length)) "tree-sitter skipped oracle inputs"

    let verdicts_match: bool = (
        $inputs
        | merge ($summaries | select successful)
        | where accepted != $it.successful
        | where not ($it.successful and ($CONTEXT_SENSITIVE_CHECKS | any {|check| $it.rejection =~ $check }))
        | each {|input|
            let luau: string = if $input.accepted { "accepts" } else { $"rejects at ($input.rejection)" }

            let grammar: string = if $input.successful { "accepts" } else { "rejects" }

            $"($input.name): Luau ($luau), tree-sitter ($grammar)"
          }
        | report verdict
    )

    let checked: list<record> = $inputs | where $it.accepted and ($it.mutation | is-empty)

    let trees: list<list<string>> = (
        $checked
        | each {|input| $SOURCES | path join $input.name }
        | parse-trees
        | parse --regex $TREE
        | get tree
        | each { parse --regex $IDENTIFIER | format pattern "{row}:{column} {end_row}:{end_column}" }
    )

    assert (($trees | length) == ($checked | length)) "tree-sitter skipped oracle inputs"

    let identifiers_match: bool = (
        $checked
        | merge ($trees | wrap found)
        | each {|input|
            let missing: list<string> = $input.identifiers | where $it not-in $input.found
            let extra: list<string> = $input.keywords | where $it in $input.found

            [
                ...($missing | each {|range| $"($input.name): Luau identifier at ($range) is not an identifier" })
                ...($extra | each {|range| $"($input.name): Luau keyword at ($range) is an identifier" })
            ]
          }
        | flatten
        | report identifier
    )

    rm --recursive $directory

    if not ($verdicts_match and $identifiers_match) {
        exit 1
    }

    print $"Matched Luau on ($inputs | length) oracle inputs"
}
