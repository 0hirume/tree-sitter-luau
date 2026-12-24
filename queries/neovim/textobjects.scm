[
  (function_declaration)
  (local_function_declaration)
  (const_function_declaration)
  (function_expression)
  (global_function_declaration)
  (extern_method)
  (class_method)
  (type_function_declaration)
] @function.outer

(function_body
  body: (block) @function.inner)

[
  (parameter)
  (variadic_parameter)
  (function_type_parameter)
] @parameter.inner @parameter.outer

[
  (line_comment)
  (block_comment)
] @comment.inner @comment.outer
