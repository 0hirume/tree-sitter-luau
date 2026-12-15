([
  (line_comment)
  (block_comment)
] @injection.content
  (#set! injection.language "comment"))

([
  (line_comment)
  (block_comment)
] @injection.content
  (#match? @injection.content "```|[~][~][~]")
  (#set! injection.language "markdown"))

((call_expression
  function: (field_expression
    table: (identifier) @_string
    field: (identifier) @_method)
  arguments: (arguments
    (expression_list
      .
      (_)
      .
      (string
        (quoted_string
          (string_content) @injection.content)))))
  (#eq? @_string "string")
  (#any-of? @_method "find" "match" "gmatch" "gsub")
  (#set! injection.language "luap"))

((method_call_expression
  method: (identifier) @_method
  arguments: (arguments
    (expression_list
      .
      (string
        (quoted_string
          (string_content) @injection.content)))))
  (#any-of? @_method "find" "match" "gmatch" "gsub")
  (#set! injection.language "luap"))

((method_call_expression
  method: (identifier) @_method
  arguments: (arguments
    (string
      (quoted_string
        (string_content) @injection.content))))
  (#any-of? @_method "find" "match" "gmatch" "gsub")
  (#set! injection.language "luap"))
