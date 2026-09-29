(identifier) @variable

((identifier) @constant
 (#match? @constant "^[A-Z][A-Z\\d_]*$"))

[
  "break"
  "case"
  "continue"
  "default"
  "do"
  "else"
  "enum"
  "for"
  "if"
  "return"
  "struct"
  "class"
  "switch"
  "while"
  "try"
  "catch"
  "finally"
  "friend"
;  "override"
;  "final"
] @keyword

; "Preprocessor"
[
  (preproc_include)
  (preproc_event)
] @keyword

[
  "="
  "-"
  "*"
  "/"
  "+"
  "%"
  "~"
  "|"
  "&"
  "^"
  "<<"
  ">>"
  "->"
  "<"
  "<="
  ">="
  ">"
  "=="
  "!="
  "!"
  "&&"
  "||"
  "-="
  "+="
  "*="
  "/="
  "%="
  "|="
  "&="
  "^="
  ">>="
  "<<="
  "--"
  "++"
] @operator

"." @delimiter
";" @delimiter

[
  (true)
  (false)
] @boolean

(conditional_expression
  [
    "?"
    ":"
  ] @keyword.conditional.ternary)

(enumerator
  name: (identifier) @constant)

(case_statement
  value: (identifier) @constant)

(string_literal) @string

(null) @constant
(dollar_parameter) @constant
(number_literal) @number
(char_literal) @number

(field_identifier) @property
(statement_identifier) @label
(type_identifier) @type
(type_descriptor) @type
(primitive_type) @type
(pointer_type
  pointer_type_specifier: _ @type)
(storage_class_specifier) @keyword

(call_expression
  function: (identifier) @function)
(call_expression
  function: (field_expression
    field: (field_identifier) @function))
(function_declarator
  declarator: (identifier) @function)

(comment) @comment
