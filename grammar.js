/**
 * @file Tree-sitter grammar for Luau
 * @license MIT
 */

/// <reference types="tree-sitter-cli/dsl" />

const PREC = {
  OR: 1,
  AND: 2,
  COMPARE: 3,
  CONCATENATE: 4,
  ADD: 5,
  MULTIPLY: 6,
  UNARY: 7,
  POWER: 8,
  CAST: 9,
  POSTFIX: 10,

  TYPE_UNION: 1,
  TYPE_INTERSECTION: 2,
  TYPE_OPTIONAL: 3,
};

const HARD_KEYWORDS = [
  "and",
  "break",
  "do",
  "else",
  "elseif",
  "end",
  "false",
  "for",
  "function",
  "if",
  "in",
  "local",
  "nil",
  "not",
  "or",
  "repeat",
  "return",
  "then",
  "true",
  "until",
  "while",
];

const CONTEXTUAL_KEYWORDS = [
  "class",
  "const",
  "continue",
  "declare",
  "export",
  "extends",
  "extern",
  "open",
  "private",
  "public",
  "read",
  "type",
  "typeof",
  "with",
  "write",
];

const BINARY_OPERATORS = [
  ["or", PREC.OR, "left"],
  ["and", PREC.AND, "left"],
  ["<", PREC.COMPARE, "left"],
  ["<=", PREC.COMPARE, "left"],
  [">", PREC.COMPARE, "left"],
  [">=", PREC.COMPARE, "left"],
  ["==", PREC.COMPARE, "left"],
  ["~=", PREC.COMPARE, "left"],
  ["..", PREC.CONCATENATE, "right"],
  ["+", PREC.ADD, "left"],
  ["-", PREC.ADD, "left"],
  ["*", PREC.MULTIPLY, "left"],
  ["/", PREC.MULTIPLY, "left"],
  ["//", PREC.MULTIPLY, "left"],
  ["%", PREC.MULTIPLY, "left"],
  ["^", PREC.POWER, "right"],
];

module.exports = grammar({
  name: "luau",

  extras: ($) => [/[ \t\v\f\r\n]/, $.line_comment, $.block_comment],

  externals: ($) => [
    $._block_comment_start,
    $._block_comment_content,
    $._block_comment_end,
    $._line_comment_start,
    $._line_comment_continuation,
    $._line_comment_prefix,
    $._line_comment_end,
    $._line_comment_content,
    $.long_string,
    $._interpolation_open,
    $.decimal_escape,
    $._call_parenthesis,
    $._type_close,
    $._ambiguous_parenthesis,
    $._attribute_name,
  ],

  reserved: {
    global: () => HARD_KEYWORDS,
  },

  word: ($) => $.identifier,

  supertypes: ($) => [$._statement, $._last_statement, $._expression, $._type],

  conflicts: ($) => [
    [$.typeof_type, $._identifier],
    [$.access_qualifier, $._identifier],
    [$.function_type_parameter, $.parenthesized_type],
    [$.function_type_parameter, $.type_list],
    [$._packed_function_type_parameters, $.function_type_parameters, $.type_list],
    [$.parenthesized_type, $.function_type_parameter, $.type_list],
    [$.function_type_parameter, $._tail_type_list, $.type_list],
    [$._tail_type_list, $.type_list],
    [$.string_type, $.property_type],
    [$.string_type, $.extern_property],
  ],

  rules: {
    source_file: ($) => optional(statements($, choice($._statement, $._export_statement))),

    block: ($) => $._block,

    _block: ($) => statements($, $._statement),

    _export_statement: ($) =>
      choice(
        alias($._exported_local_declaration, $.local_declaration),
        alias($._exported_const_declaration, $.const_declaration),
        alias($._exported_function_declaration, $.function_declaration),
        alias($._exported_class_declaration, $.class_declaration),
      ),

    _last_statement: ($) => choice($.return_statement, $.break_statement, $.continue_statement),

    _statement: ($) =>
      choice(
        $.assignment_statement,
        $.compound_assignment_statement,
        $.expression_statement,
        $.local_declaration,
        $.const_declaration,
        $.function_declaration,
        $.local_function_declaration,
        $.const_function_declaration,
        $.class_declaration,
        $.type_alias_declaration,
        $.type_function_declaration,
        $.declare_global,
        $.declare_function,
        $.extern_type_declaration,
        $.do_statement,
        $.while_statement,
        $.repeat_statement,
        $.if_statement,
        $.numeric_for_statement,
        $.generic_for_statement,
      ),

    local_declaration: ($) => seq("local", $._local_bindings),

    _exported_local_declaration: ($) => seq("export", "local", $._local_bindings),

    _local_bindings: ($) =>
      seq(
        field("bindings", $.binding_list),
        optional(seq("=", field("values", $.expression_list))),
      ),

    const_declaration: ($) => seq("const", $._constant_bindings),

    _exported_const_declaration: ($) => seq("export", "const", $._constant_bindings),

    _constant_bindings: ($) =>
      seq(field("bindings", $.binding_list), "=", field("values", $.expression_list)),

    binding_list: ($) => commaSep1($.binding),

    binding: ($) => seq(field("name", $._identifier), optional(seq(":", field("type", $._type)))),

    assignment_statement: ($) =>
      seq(field("left", $.assignment_target_list), "=", field("right", $.expression_list)),

    assignment_target_list: ($) => commaSep1($._assignment_target),

    _assignment_target: ($) => choice($._identifier, $.field_expression, $.index_expression),

    compound_assignment_statement: ($) =>
      seq(
        field("left", $._assignment_target),
        field("operator", choice("+=", "-=", "*=", "/=", "//=", "%=", "^=", "..=")),
        field("right", $._expression),
      ),

    expression_statement: ($) => choice($.call_expression, $.method_call_expression),

    function_declaration: ($) =>
      seq(
        optional(field("attributes", $.attributes)),
        "function",
        field("name", $.function_name),
        $.function_body,
      ),

    _exported_function_declaration: ($) =>
      seq(
        optional(field("attributes", $.attributes)),
        "export",
        "function",
        field("name", alias($._exported_function_name, $.function_name)),
        $.function_body,
      ),

    _exported_function_name: ($) => field("name", $._identifier),

    local_function_declaration: ($) =>
      seq(
        optional(field("attributes", $.attributes)),
        "local",
        "function",
        field("name", $._identifier),
        $.function_body,
      ),

    const_function_declaration: ($) =>
      seq(
        optional(field("attributes", $.attributes)),
        "const",
        "function",
        field("name", $._identifier),
        $.function_body,
      ),

    class_declaration: ($) =>
      prec(1, seq(optional(choice("local", "const")), optional("open"), $._class_definition)),

    _exported_class_declaration: ($) =>
      prec(1, seq("export", optional("open"), $._class_definition)),

    _class_definition: ($) =>
      prec(
        1,
        seq(
          "class",
          field("name", $._identifier),
          optional(seq("extends", field("superclass", $.class_reference))),
          repeat(field("member", $._class_member)),
          "end",
        ),
      ),

    class_reference: ($) =>
      choice(
        $._identifier,
        seq(field("module", $._identifier), ".", field("name", $._identifier)),
        seq(field("module", $._identifier), "[", field("key", $._expression), "]"),
      ),

    _class_member: ($) => choice($.class_property, $.class_method),

    class_property: ($) =>
      seq(
        choice("public", "private"),
        field("name", $._identifier),
        optional(seq(":", field("type", $._type))),
      ),

    class_method: ($) =>
      seq(
        optional(choice("public", "private")),
        "function",
        field("name", $._identifier),
        alias($._method_body, $.function_body),
      ),

    function_name: ($) =>
      seq(
        field("name", $._identifier),
        repeat(seq(".", field("field", $._identifier))),
        optional(seq(":", field("method", $._identifier))),
      ),

    function_body: ($) => functionBody($, $.parameter_list),

    _method_body: ($) => functionBody($, alias($._method_parameter_list, $.parameter_list)),

    parameter_list: ($) =>
      seq("(", optional(parameterTail($.parameter, $.variadic_parameter)), ")"),

    _method_parameter_list: ($) =>
      seq(
        "(",
        optional(
          choice(
            seq(
              alias($._self_parameter, $.parameter),
              optional(seq(",", parameterTail($.parameter, $.variadic_parameter))),
            ),
            parameterTail($.parameter, $.variadic_parameter),
          ),
        ),
        ")",
      ),

    _self_parameter: ($) => field("name", alias("self", $.identifier)),

    parameter: ($) => seq(field("name", $._identifier), optional(seq(":", field("type", $._type)))),

    variadic_parameter: ($) =>
      seq("...", optional(seq(":", field("type", choice($._type, $.generic_type_pack))))),

    do_statement: ($) => seq("do", optional(field("body", $.block)), "end"),

    while_statement: ($) =>
      seq(
        "while",
        optional(seq(choice("local", "const"), field("binding", $.binding), "=")),
        field("condition", $._expression),
        "do",
        optional(field("body", $.block)),
        "end",
      ),

    repeat_statement: ($) =>
      seq("repeat", optional(field("body", $.block)), "until", field("condition", $._expression)),

    if_statement: ($) =>
      seq(
        "if",
        choice(
          seq(field("condition", $._expression), "then", optional(field("consequence", $.block))),
          $.if_local_clause,
        ),
        repeat(field("alternative", $.elseif_clause)),
        optional(field("alternative", $.else_clause)),
        "end",
      ),

    _if_local_condition: ($) =>
      seq(
        choice("local", "const"),
        field("binding", $.binding),
        "=",
        field("condition", $._expression),
        "then",
      ),

    if_local_clause: ($) => seq($._if_local_condition, optional(field("consequence", $.block))),

    elseif_clause: ($) =>
      seq(
        "elseif",
        choice(
          seq(field("condition", $._expression), "then", optional(field("consequence", $.block))),
          $.if_local_clause,
        ),
      ),

    else_clause: ($) => seq("else", optional(field("body", $.block))),

    numeric_for_statement: ($) =>
      seq(
        "for",
        field("binding", $.binding),
        "=",
        field("start", $._expression),
        ",",
        field("end", $._expression),
        optional(seq(",", field("step", $._expression))),
        "do",
        optional(field("body", $.block)),
        "end",
      ),

    generic_for_statement: ($) =>
      seq(
        "for",
        field("bindings", $.binding_list),
        "in",
        field("values", $.expression_list),
        "do",
        optional(field("body", $.block)),
        "end",
      ),

    return_statement: ($) =>
      prec.right(seq("return", optional(field("values", $.expression_list)))),

    break_statement: () => "break",

    continue_statement: () => "continue",

    expression_list: ($) => prec.right(commaSep1($._expression)),

    _expression: ($) =>
      choice($._simple_expression, $.unary_expression, $.binary_expression, $.type_cast_expression),

    _simple_expression: ($) =>
      choice(
        $.nil,
        $.boolean,
        $.number,
        $.string,
        $.vararg_expression,
        $.function_expression,
        $.table_constructor,
        $.if_expression,
        $._prefix_expression,
      ),

    parenthesized_expression: ($) => seq("(", $._expression, ")"),

    function_expression: ($) =>
      seq(optional(field("attributes", $.attributes)), "function", $.function_body),

    if_expression: ($) =>
      prec.right(
        seq(
          "if",
          choice(
            seq(field("condition", $._expression), "then", field("consequence", $._expression)),
            $.if_local_expression_clause,
          ),
          repeat(field("alternative", $.elseif_expression_clause)),
          "else",
          field("alternative", $._expression),
        ),
      ),

    elseif_expression_clause: ($) =>
      seq(
        "elseif",
        choice(
          seq(field("condition", $._expression), "then", field("consequence", $._expression)),
          $.if_local_expression_clause,
        ),
      ),

    if_local_expression_clause: ($) =>
      seq($._if_local_condition, field("consequence", $._expression)),

    unary_expression: ($) =>
      prec(
        PREC.UNARY,
        seq(field("operator", choice("not", "-", "#")), field("operand", $._expression)),
      ),

    binary_expression: ($) =>
      choice(
        ...BINARY_OPERATORS.map(([operator, precedence, associativity]) => {
          const rule = seq(
            field("left", $._expression),
            field("operator", operator),
            field("right", $._expression),
          );

          return associativity === "right"
            ? prec.right(precedence, rule)
            : prec.left(precedence, rule);
        }),
      ),

    type_cast_expression: ($) =>
      prec.left(PREC.CAST, seq(field("value", $._simple_expression), "::", field("type", $._type))),

    field_expression: ($) =>
      prec.left(
        PREC.POSTFIX,
        seq(field("table", $._prefix_expression), ".", field("field", $._identifier)),
      ),

    index_expression: ($) =>
      prec.left(
        PREC.POSTFIX,
        seq(field("table", $._prefix_expression), "[", field("index", $._expression), "]"),
      ),

    call_expression: ($) =>
      prec.left(
        PREC.POSTFIX,
        seq(field("function", $._prefix_expression), field("arguments", $.arguments)),
      ),

    method_call_expression: ($) =>
      prec.left(
        PREC.POSTFIX,
        seq(
          field("receiver", $._prefix_expression),
          ":",
          field("method", $._identifier),
          optional(field("type_arguments", $.explicit_type_arguments)),
          field("arguments", $.arguments),
        ),
      ),

    type_instantiation_expression: ($) =>
      prec.left(
        PREC.POSTFIX,
        seq(
          field("function", $._prefix_expression),
          field("type_arguments", $.explicit_type_arguments),
        ),
      ),

    explicit_type_arguments: ($) => seq("<<", optional($.type_argument_list), ">>"),

    _prefix_expression: ($) =>
      choice(
        $._identifier,
        $.parenthesized_expression,
        $.field_expression,
        $.index_expression,
        $.call_expression,
        $.method_call_expression,
        $.type_instantiation_expression,
      ),

    arguments: ($) =>
      choice(
        seq(alias($._call_parenthesis, "("), optional($.expression_list), ")"),
        $.table_constructor,
        alias($._string_literal, $.string),
      ),

    table_constructor: ($) =>
      seq(
        "{",
        optional(seq(sep1($.table_field, choice(",", ";")), optional(choice(",", ";")))),
        "}",
      ),

    table_field: ($) =>
      choice(
        seq("[", field("key", $._expression), "]", "=", field("value", $._expression)),
        seq(field("key", $._identifier), "=", field("value", $._expression)),
        field("value", $._expression),
      ),

    vararg_expression: () => "...",

    nil: () => "nil",

    boolean: () => choice("true", "false"),

    number: () =>
      token(
        choice(
          /0[xX][0-9a-fA-F_]+/,
          /0[bB][01_]+/,
          /(?:[0-9][0-9_]*(?:\.[0-9_]*)?|\.[0-9][0-9_]*)(?:[eE][+-]?[0-9_]+)?/,
        ),
      ),

    string: ($) => choice($._string_literal, $.interpolated_string),

    _string_literal: ($) => choice($.quoted_string, $.long_string),

    quoted_string: ($) =>
      choice(
        seq(
          '"',
          repeat(choice(alias($._double_string_content, $.string_content), $.escape_sequence)),
          token.immediate('"'),
        ),
        seq(
          "'",
          repeat(choice(alias($._single_string_content, $.string_content), $.escape_sequence)),
          token.immediate("'"),
        ),
      ),

    _double_string_content: () => token.immediate(prec(1, /[^"\\\r\n]+/)),

    _single_string_content: () => token.immediate(prec(1, /[^'\\\r\n]+/)),

    interpolation_content: () => token.immediate(prec(1, /[^`{\\\r\n]+/)),

    escape_sequence: ($) =>
      choice(
        $.unicode_escape,
        $.decimal_escape,
        $.hex_escape,
        $.whitespace_escape,
        $.simple_escape,
      ),

    unicode_escape: ($) =>
      seq(
        token.immediate("\\u"),
        token.immediate("{"),
        alias(token.immediate(/[0-9a-fA-F]+/), $.escape_codepoint),
        token.immediate("}"),
      ),

    hex_escape: () => token.immediate(/\\x[0-9a-fA-F]{2}/),

    whitespace_escape: () => token.immediate(prec(2, seq("\\z", repeat(/[ \t\v\f\r\n]/)))),

    simple_escape: () => token.immediate(choice(/\\[^0-9uxz\r\n]/, /\\(?:\r\n|\r|\n)/)),

    interpolated_string: ($) =>
      seq(
        "`",
        repeat(
          choice(
            $.interpolation_content,
            $.escape_sequence,
            seq(alias($._interpolation_open, "{"), field("expression", $._expression), "}"),
          ),
        ),
        token.immediate("`"),
      ),

    type_alias_declaration: ($) =>
      seq(
        optional("export"),
        "type",
        field("name", $._identifier),
        optional(field("generics", $.generic_definition_list)),
        "=",
        field("value", $._type),
      ),

    type_function_declaration: ($) =>
      seq(optional("export"), "type", "function", field("name", $._identifier), $.function_body),

    generic_definition_list: ($) => {
      const requiredType = alias($._required_generic_type_definition, $.generic_type_definition);
      const defaultType = alias($._default_generic_type_definition, $.generic_type_definition);

      const requiredPack = alias(
        $._required_generic_type_pack_definition,
        $.generic_type_pack_definition,
      );

      const defaultPack = alias(
        $._default_generic_type_pack_definition,
        $.generic_type_pack_definition,
      );

      return seq(
        "<",
        choice(
          seq(
            commaSep1(requiredType),
            optional(seq(",", commaSep1(defaultType))),
            optional(seq(",", commaSep1(defaultPack))),
          ),
          seq(
            commaSep1(requiredType),
            ",",
            commaSep1(requiredPack),
            optional(seq(",", commaSep1(defaultPack))),
          ),
          seq(commaSep1(defaultType), optional(seq(",", commaSep1(defaultPack)))),
          seq(commaSep1(requiredPack), optional(seq(",", commaSep1(defaultPack)))),
          commaSep1(defaultPack),
        ),
        alias($._type_close, ">"),
      );
    },

    _required_generic_type_definition: ($) => field("name", $._identifier),

    _default_generic_type_definition: ($) =>
      seq(field("name", $._identifier), "=", field("default", $._type)),

    _required_generic_type_pack_definition: ($) => seq(field("name", $._identifier), "..."),

    _default_generic_type_pack_definition: ($) =>
      seq(field("name", $._identifier), "...", "=", field("default", $._type_pack)),

    generic_parameter_list: ($) =>
      seq(
        "<",
        choice(
          seq(commaSep1($.generic_type), optional(seq(",", commaSep1($.generic_type_pack)))),
          commaSep1($.generic_type_pack),
        ),
        alias($._type_close, ">"),
      ),

    generic_type: ($) => field("name", $._identifier),

    generic_type_pack: ($) => seq(field("name", $._identifier), "..."),

    _type: ($) =>
      choice($._type_atom, $.union_type, $.intersection_type, $.optional_type, $.leading_type),

    _type_atom: ($) =>
      choice(
        $.type_reference,
        $.nil_type,
        $.boolean_type,
        $.string_type,
        $.typeof_type,
        $.table_type,
        $.function_type,
        $.attributed_function_type,
        $.parenthesized_type,
      ),

    type_reference: ($) =>
      prec.right(
        seq(
          optional(seq(field("module", $._identifier), ".")),
          field("name", $._identifier),
          optional(
            seq("<", optional(field("arguments", $.type_argument_list)), alias($._type_close, ">")),
          ),
        ),
      ),

    type_argument_list: ($) => commaSep1($._type_argument),

    _type_argument: ($) => choice($._type, $._type_pack),

    nil_type: () => "nil",

    boolean_type: () => choice("true", "false"),

    string_type: ($) => $._string_literal,

    typeof_type: ($) => seq("typeof", "(", field("value", $._expression), ")"),

    parenthesized_type: ($) => seq("(", $._type, ")"),

    function_type: ($) =>
      seq(
        optional(field("generics", $.generic_parameter_list)),
        field("parameters", $.function_type_parameters),
        "->",
        field("return_type", $._return_type),
      ),

    _packed_function_type_parameters: ($) => prec(2, seq("(", $._variadic_type_pack, ")")),

    _packed_function_type: ($) =>
      seq(
        field("parameters", alias($._packed_function_type_parameters, $.function_type_parameters)),
        "->",
        field("return_type", $._return_type),
      ),

    attributed_function_type: ($) =>
      seq(field("attributes", $.attributes), field("type", $.function_type)),

    function_type_parameters: ($) =>
      seq(
        "(",
        optional(
          choice(
            commaSep1($.function_type_parameter),
            seq(commaSep1($.function_type_parameter), ",", $._variadic_type_pack),
            $._variadic_type_pack,
          ),
        ),
        ")",
      ),

    function_type_parameter: ($) =>
      seq(optional(seq(field("name", $._identifier), ":")), field("type", $._type)),

    _return_type: ($) =>
      choice(
        alias($._packed_function_type, $.function_type),
        $._type,
        $._type_pack,
        alias($._tail_type_pack, $.type_pack),
        alias($._suffixed_pack_optional, $.optional_type),
        alias($._suffixed_pack_union, $.union_type),
        alias($._suffixed_pack_intersection, $.intersection_type),
      ),

    // Luau applies a return type suffix to a pack of one type and a tail.
    _tail_type_pack: ($) => seq("(", alias($._tail_type_list, $.type_list), ")"),

    _tail_type_list: ($) => prec.dynamic(1, seq($._type, ",", prec(1, $._variadic_type_pack))),

    _suffixed_pack_optional: ($) =>
      prec.left(PREC.TYPE_OPTIONAL, seq(field("type", alias($._tail_type_pack, $.type_pack)), "?")),

    _suffixed_pack_union: ($) =>
      prec.left(
        PREC.TYPE_UNION,
        seq(
          field(
            "left",
            choice(
              alias($._tail_type_pack, $.type_pack),
              alias($._suffixed_pack_optional, $.optional_type),
              alias($._suffixed_pack_union, $.union_type),
            ),
          ),
          "|",
          field("right", $._union_operand),
        ),
      ),

    _suffixed_pack_intersection: ($) =>
      prec.left(
        PREC.TYPE_INTERSECTION,
        seq(
          field(
            "left",
            choice(
              alias($._tail_type_pack, $.type_pack),
              alias($._suffixed_pack_intersection, $.intersection_type),
            ),
          ),
          "&",
          field("right", $._type_atom),
        ),
      ),

    _type_pack: ($) => choice($.type_pack, $.variadic_type_pack, $.generic_type_pack),

    type_pack: ($) => seq("(", optional($.type_list), ")"),

    type_list: ($) =>
      prec.right(
        choice(
          commaSep1($._type),
          seq(commaSep1($._type), ",", prec(1, $._variadic_type_pack)),
          prec(1, $._variadic_type_pack),
        ),
      ),

    _variadic_type_pack: ($) => choice($.variadic_type_pack, $.generic_type_pack),

    variadic_type_pack: ($) => seq("...", field("type", $._type)),

    table_type: ($) => seq("{", optional(choice($.array_type, $._table_type_members)), "}"),

    array_type: ($) =>
      seq(optional(field("access", $.access_qualifier)), field("element", $._type)),

    _table_type_members: ($) =>
      choice(
        seq($.property_type, optional(seq(choice(",", ";"), optional($._table_type_members)))),
        seq($.indexer_type, optional(seq(choice(",", ";"), optional($._table_properties)))),
      ),

    _table_properties: ($) =>
      seq($.property_type, optional(seq(choice(",", ";"), optional($._table_properties)))),

    property_type: ($) =>
      prec.dynamic(
        1,
        seq(
          optional(field("access", $.access_qualifier)),
          field("name", choice($._identifier, seq("[", $._string_literal, "]"))),
          ":",
          field("type", $._type),
        ),
      ),

    indexer_type: ($) =>
      seq(
        optional(field("access", $.access_qualifier)),
        "[",
        field("key", $._type),
        "]",
        ":",
        field("value", $._type),
      ),

    access_qualifier: () => choice("read", "write"),

    union_type: ($) =>
      prec.left(
        PREC.TYPE_UNION,
        seq(
          field("left", choice($._union_operand, $.union_type)),
          "|",
          field("right", $._union_operand),
        ),
      ),

    intersection_type: ($) =>
      prec.left(
        PREC.TYPE_INTERSECTION,
        seq(
          field("left", choice($._type_atom, $.intersection_type)),
          "&",
          field("right", $._type_atom),
        ),
      ),

    optional_type: ($) => prec.left(PREC.TYPE_OPTIONAL, seq(field("type", $._union_operand), "?")),

    _union_operand: ($) => prec(PREC.TYPE_UNION, choice($._type_atom, $.optional_type)),

    leading_type: ($) =>
      prec.right(
        choice(
          seq(field("operator", "|"), field("type", choice($._union_operand, $.union_type))),
          seq(field("operator", "&"), field("type", choice($._type_atom, $.intersection_type))),
        ),
      ),

    declare_global: ($) =>
      seq("declare", field("name", $._identifier), ":", field("type", $._type)),

    declare_function: ($) =>
      seq(
        optional(field("attributes", $.attributes)),
        "declare",
        "function",
        field("name", $._identifier),
        optional(field("generics", $.generic_parameter_list)),
        field("parameters", $.declare_parameter_list),
        optional(seq(":", field("return_type", $._return_type))),
      ),

    declare_parameter_list: ($) =>
      seq(
        "(",
        optional(
          choice(
            commaSep1($.declare_parameter),
            seq(commaSep1($.declare_parameter), ",", $.declare_variadic_parameter),
            $.declare_variadic_parameter,
          ),
        ),
        ")",
      ),

    declare_parameter: ($) => seq(field("name", $._identifier), ":", field("type", $._type)),

    declare_variadic_parameter: ($) =>
      seq("...", ":", field("type", choice($._type, $.generic_type_pack))),

    extern_type_declaration: ($) =>
      seq(
        "declare",
        "extern",
        "type",
        field("name", $._identifier),
        optional(seq("extends", field("supertype", $._identifier))),
        "with",
        repeat(field("member", $._extern_member)),
        optional(seq(field("member", $.extern_indexer), repeat(field("member", $._extern_member)))),
        "end",
      ),

    _extern_member: ($) => choice($.extern_property, $.extern_method),

    extern_property: ($) =>
      prec.dynamic(
        1,
        seq(
          optional(field("access", $.access_qualifier)),
          field("name", choice($._identifier, seq("[", $._string_literal, "]"))),
          ":",
          field("type", $._type),
        ),
      ),

    extern_indexer: ($) =>
      seq(
        optional(field("access", $.access_qualifier)),
        "[",
        field("key", $._type),
        "]",
        ":",
        field("value", $._type),
      ),

    extern_method: ($) =>
      seq(
        optional(field("attributes", $.attributes)),
        "function",
        field("name", $._identifier),
        optional(field("generics", $.generic_parameter_list)),
        field("parameters", alias($._extern_parameter_list, $.parameter_list)),
        optional(seq(":", field("return_type", $._return_type))),
      ),

    _extern_parameter_list: ($) =>
      seq(
        "(",
        alias($._self_parameter, $.parameter),
        optional(
          seq(
            ",",
            parameterTail(
              alias($.declare_parameter, $.parameter),
              alias($.declare_variadic_parameter, $.variadic_parameter),
            ),
          ),
        ),
        ")",
      ),

    attributes: ($) => repeat1($.attribute),

    attribute: ($) =>
      choice(
        seq("@", field("name", alias($._attribute_name, $.identifier))),
        seq("@[", commaSep1($.parameterized_attribute), "]"),
      ),

    parameterized_attribute: ($) =>
      choice(
        seq(
          field("name", alias(choice("checked", "native", "noinline"), $.identifier)),
          optional(field("arguments", $.attribute_argument)),
        ),
        seq(
          field("name", alias("deprecated", $.identifier)),
          optional(field("arguments", alias($._deprecated_argument, $.attribute_argument))),
        ),
      ),

    _deprecated_argument: ($) =>
      choice(
        alias($._deprecated_table, $.literal_table),
        seq("(", optional(alias($._deprecated_table, $.literal_table)), ")"),
      ),

    _deprecated_table: ($) =>
      seq(
        "{",
        optional(
          seq(
            sep1(alias($._deprecated_field, $.literal_field), choice(",", ";")),
            optional(choice(",", ";")),
          ),
        ),
        "}",
      ),

    _deprecated_field: ($) =>
      seq(
        field("key", alias(choice("use", "reason"), $.identifier)),
        "=",
        field("value", $._string_literal),
      ),

    attribute_argument: ($) =>
      choice($._string_literal, $.literal_table, seq("(", optional(commaSep1($._literal)), ")")),

    _literal: ($) => choice($.nil, $.boolean, $.number, $._string_literal, $.literal_table),

    literal_table: ($) =>
      seq(
        "{",
        optional(seq(sep1($.literal_field, choice(",", ";")), optional(choice(",", ";")))),
        "}",
      ),

    literal_field: ($) =>
      choice(
        seq(field("key", $._identifier), "=", field("value", $._literal)),
        field("value", $._literal),
      ),

    identifier: () => /[A-Za-z_][A-Za-z0-9_]*/,

    _identifier: ($) =>
      choice($.identifier, ...CONTEXTUAL_KEYWORDS.map((keyword) => alias(keyword, $.identifier))),

    line_comment: ($) =>
      seq(
        alias($._line_comment_start, $.comment_delimiter),
        optional($._line_comment_content),
        repeat(
          seq(
            $._line_comment_continuation,
            alias($._line_comment_prefix, $.comment_delimiter),
            optional($._line_comment_content),
          ),
        ),
        $._line_comment_end,
      ),

    block_comment: ($) =>
      seq(
        alias($._block_comment_start, $.comment_delimiter),
        optional($._block_comment_content),
        alias($._block_comment_end, $.comment_delimiter),
      ),
  },
});

function statements($, statement) {
  return choice(
    seq(repeat1(seq(statement, optional(";"))), optional(seq($._last_statement, optional(";")))),
    seq($._last_statement, optional(";")),
  );
}

function functionBody($, parameters) {
  return seq(
    optional(field("generics", $.generic_parameter_list)),
    field("parameters", parameters),
    optional(seq(":", field("return_type", $._return_type))),
    optional(field("body", $.block)),
    "end",
  );
}

function parameterTail(parameter, variadic) {
  return choice(commaSep1(parameter), seq(commaSep1(parameter), ",", variadic), variadic);
}

function commaSep1(rule) {
  return sep1(rule, ",");
}

function sep1(rule, separator) {
  return seq(rule, repeat(seq(separator, rule)));
}
