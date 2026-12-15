[
  (do_statement)
  (while_statement)
  (repeat_statement)
  (if_statement)
  (numeric_for_statement)
  (generic_for_statement)
  (function_body)
  (extern_type_declaration)
  (class_declaration)
  (table_constructor)
  (table_type)
  (literal_table)
  (arguments)
  (parameter_list)
  (declare_parameter_list)
  (function_type_parameters)
  (return_statement)
  (method_call_expression)
  (index_expression)
] @indent.begin

(return_statement
  (expression_list
    [
      (call_expression)
      (method_call_expression)
    ])) @indent.dedent

(ERROR
  "function") @indent.begin

[
  "end"
  ")"
  "]"
  "}"
] @indent.end

[
  "end"
  "then"
  "until"
  "else"
  "elseif"
  ")"
  "]"
  "}"
] @indent.branch

[
  (line_comment)
  (block_comment)
  (string)
] @indent.auto
