[
  (function_declaration)
  (local_function_declaration)
  (const_function_declaration)
  (function_expression)
  (global_function_declaration)
  (extern_method)
  (class_method)
  (type_function_declaration)
] @function.around

(function_body
  body: (block) @function.inside)

[
  (parameter)
  (variadic_parameter)
  (function_type_parameter)
] @parameter.inside @parameter.around

[
  (line_comment)
  (block_comment)
] @comment.inside @comment.around
