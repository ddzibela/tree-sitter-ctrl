/**
 * @file WinCC OA control language
 * @author Denis  Dzíbela
 * @license MIT
 */

/// <reference types="tree-sitter-cli/dsl" />
// @ts-check
const PREC = {
  ASSIGNMENT: -2,
  CONDITIONAL: -1,
  DEFAULT: 0,
  LOGICAL_OR: 1,
  LOGICAL_AND: 2,
  INCLUSIVE_OR: 3,
  EXCLUSIVE_OR: 4,
  BITWISE_AND: 5,
  EQUAL: 6,
  RELATIONAL: 7,
  OFFSETOF: 8,
  SHIFT: 9,
  ADD: 10,
  MULTIPLY: 11,
  CAST: 12,
  SIZEOF: 13,
  UNARY: 14,
  DEFINITION: 15,
  CALL: 16,
  FIELD: 17,
  SUBSCRIPT: 18,
};

module.exports = grammar({
  name: 'ctrl',

  conflicts: $ => [
    [$.type_specifier, $._declarator],
    [$.type_specifier, $.expression],
    [$.type_specifier],
    [$.enum_specifier],
    [$.type_specifier, $._old_style_parameter_list],
    [$.parameter_list, $._old_style_parameter_list],
    [$._block_item, $.statement],
    [$.type_qualifier, $.extension_expression],
    [$._declarator, $.expression],
    [$.expression, $._declarator, $.type_specifier],
    [$._field_declarator, $.pure_virtual_method_declaration],
  ],

  extras: $ => [
    /\s|\\\r?\n/,
    $.comment,
  ],

  inline: $ => [
    $._type_identifier,
    $._field_identifier,
    $._statement_identifier,
    $._non_case_statement,
    $._assignment_left_expression,
    $._expression_not_binary,
  ],

  supertypes: $ => [
    $.expression,
    $.statement,
    $.type_specifier,
    $._declarator,
    $._field_declarator,
    $._abstract_declarator,
  ],

  word: $ => $.identifier,

  reserved: {
    // Built-in types and control keywords can not be used as names
    global: $ => [
      $.primitive_type,
      'shape', 'dyn_shape', 'dyn_dyn_shape',
      'vector', 'shared_ptr', 'class_ptr',
      'if', 'else', 'switch', 'case', 'default', 'while', 'for', 'do',
      'break', 'continue', 'return', 'try', 'catch', 'finally',
    ],
    // except for member access: `m.time`
    member: _ => [],
  },

  rules: {
    translation_unit: $ => repeat($._top_level_item),

    // Only declarations and directives are allowed at the top level, statements have to be inside of a function
    _top_level_item: $ => choice(
      $.function_definition,
      alias($._old_style_function_definition, $.function_definition),
      $.declaration,
      $._type_definition,
      $.alias_declaration,
      $.preproc_include,
      $.preproc_event,
      $.preproc_property,
      ';',
    ),

    _block_item: $ => choice(
      $.function_definition,
      alias($._old_style_function_definition, $.function_definition),
      $.declaration,
      $.statement,
      $._type_definition,
      $.alias_declaration,
    ),

    // "Preprocessor"

    preproc_include: $ => seq(
      preprocessor('uses'),
      field('path', $.string_literal),
    ),

    preproc_event: $ => prec.right(seq(
      preprocessor('event'),
      field('declarator', choice(
        alias($._event_declarator, $.function_declarator),
        $.identifier,
      )),
    )),

    _event_declarator: $ => seq(
      field('declarator', $.identifier),
      field('parameters', $.parameter_list),
    ),

    // Panel property, the type may also be a non-CTRL one: `#property color myColor`
    preproc_property: $ => seq(
      preprocessor('property'),
      field('type', $.type_specifier),
      field('name', $.identifier),
    ),

    // Main Grammar

    function_definition: $ => prec(PREC.DEFINITION, seq(
      // The return type may be omitted, even if there are modifiers: `synchronized foo() {}`
      optional(choice($._declaration_specifiers, repeat1($._declaration_modifiers))),
      field('declarator', $._declarator),
      field('body', choice($.synchronized_statement, $.compound_statement)),
    )),

    _old_style_function_definition: $ => seq(
      optional($._declaration_specifiers),
      field('declarator', alias($._old_style_function_declarator, $.function_declarator)),
      repeat1($.declaration),
      field('body', choice($.synchronized_statement, $.compound_statement)),
    ),

    declaration: $ => seq(
      $._declaration_specifiers,
      commaSep1(field('declarator', choice(
        $._declarator,
        $.init_declarator,
      ))),
      ';',
    ),

    _declaration_modifiers: $ => choice(
      $.storage_class_specifier,
      $.type_qualifier,
    ),

    _declaration_specifiers: $ => prec.right(seq(
      repeat($._declaration_modifiers),
      field('type', $.type_specifier),
      repeat($._declaration_modifiers),
    )),

    _declarator: $ => choice(
      $.reference_declarator,
      $.pointer_declarator,
      $.function_declarator,
      $.array_declarator,
      $.identifier,
    ),

    _field_declarator: $ => choice(
      alias($.pointer_field_declarator, $.pointer_declarator),
      alias($.function_field_declarator, $.function_declarator),
      alias($.array_field_declarator, $.array_declarator),
      $.operator_name,
      $._field_identifier,
    ),

    // Operator methods, `&&` and `||` can not be overloaded
    operator_name: _ => seq(
      'operator',
      choice(
        '==', '!=', '>', '<', '>=', '<=',
        '+', '-', '*', '/', '%',
        '&', '|', '^', '<<', '>>',
      ),
    ),

    _abstract_declarator: $ => choice(
      $.abstract_pointer_declarator,
      $.abstract_function_declarator,
      $.abstract_array_declarator,
    ),

    // The lock variable of `synchronized (lock)`
    parenthesized_declarator: $ => seq(
      '(',
      $._declarator,
      ')',
    ),

    pointer_declarator: $ => prec.dynamic(1, prec.right(seq(
      '*',
      repeat($.type_qualifier),
      field('declarator', $._declarator),
    ))),
    pointer_field_declarator: $ => prec.dynamic(1, prec.right(seq(
      '*',
      repeat($.type_qualifier),
      field('declarator', $._field_declarator),
    ))),
    abstract_pointer_declarator: $ => prec.dynamic(1, prec.right(seq('*',
      repeat($.type_qualifier),
      field('declarator', optional($._abstract_declarator)),
    ))),

    function_declarator: $ => prec.right(1,
      seq(
        field('declarator', $._declarator),
        field('parameters', $.parameter_list),
      ),
    ),

    function_field_declarator: $ => prec.right(1, seq(
      field('declarator', $._field_declarator),
      field('parameters', $.parameter_list),
      repeat($.virtual_specifier),
    )),
    abstract_function_declarator: $ => prec(1, seq(
      field('declarator', optional($._abstract_declarator)),
      field('parameters', $.parameter_list),
    )),

    _old_style_function_declarator: $ => seq(
      field('declarator', $._declarator),
      field('parameters', alias($._old_style_parameter_list, $.parameter_list)),
    ),

    array_declarator: $ => prec(1, seq(
      field('declarator', $._declarator),
      '[',
      repeat(choice($.type_qualifier, 'static')),
      field('size', optional(choice($.expression, '*'))),
      ']',
    )),
    array_field_declarator: $ => prec(1, seq(
      field('declarator', $._field_declarator),
      '[',
      repeat(choice($.type_qualifier, 'static')),
      field('size', optional(choice($.expression, '*'))),
      ']',
    )),
    abstract_array_declarator: $ => prec(1, seq(
      field('declarator', optional($._abstract_declarator)),
      '[',
      repeat(choice($.type_qualifier, 'static')),
      field('size', optional(choice($.expression, '*'))),
      ']',
    )),

    init_declarator: $ => seq(
      field('declarator', $._declarator),
      '=',
      field('value', choice($.initializer_list, $.expression)),
    ),

    reference_declarator: $ => prec.dynamic(1, prec.right(seq('&', $._declarator))),

    compound_statement: $ => seq(
      '{',
      repeat($._block_item),
      '}',
    ),

    // `synchronized (` always starts the statement, never a declaration
    synchronized_statement: $ => prec(1, seq(
      'synchronized',
      $.parenthesized_declarator,
      $.compound_statement,
    )),

    storage_class_specifier: _ => choice(
      'static',
      'public',
      'private',
      'protected',
      'synchronized',
    ),

    type_qualifier: $ => choice(
      'const',
      'global',
    ),

    type_specifier: $ => choice(
      $.primitive_type,
      $._type_identifier,
      $.pointer_type,
      $.shape_type,
    ),

    primitive_type: _ => token(choice(
      'bool',
      'char',
      'int',
      'float',
      'double',
      'void',
      //WinCC OA specifics
      'anytype',
      'atime',
      'bit32',
      'bit64',
      'blob',
      'dbCommand',
      'dbConnection',
      'dbRecordset',
      'dpIdentifier',
      'errClass',
      'file',
      'idispatch',
      'langString',
      'long',
      'mapping',
      'mixed',
      'string',
      'time',
      'uint',
      'unsigned',
      'ulong',
      'va_list',
      'function_ptr',
      //WinCC OA array types
      ...['', 'dyn_'].map(x => `${x}dyn_anytype`),
      ...['', 'dyn_'].map(x => `${x}dyn_atime`),
      ...['', 'dyn_'].map(x => `${x}dyn_bit32`),
      ...['', 'dyn_'].map(x => `${x}dyn_bit64`),
      ...['', 'dyn_'].map(x => `${x}dyn_blob`),
      ...['', 'dyn_'].map(x => `${x}dyn_bool`),
      ...['', 'dyn_'].map(x => `${x}dyn_char`),
      ...['', 'dyn_'].map(x => `${x}dyn_errClass`),
      ...['', 'dyn_'].map(x => `${x}dyn_float`),
      ...['', 'dyn_'].map(x => `${x}dyn_int`),
      ...['', 'dyn_'].map(x => `${x}dyn_langString`),
      ...['', 'dyn_'].map(x => `${x}dyn_long`),
      ...['', 'dyn_'].map(x => `${x}dyn_mapping`),
      ...['', 'dyn_'].map(x => `${x}dyn_mixed`),
      ...['', 'dyn_'].map(x => `${x}dyn_string`),
      ...['', 'dyn_'].map(x => `${x}dyn_time`),
      ...['', 'dyn_'].map(x => `${x}dyn_uint`),
      ...['', 'dyn_'].map(x => `${x}dyn_ulong`),
    )),

    pointer_type: $ => prec.right(seq(
      field('pointer_type_specifier',
        choice(
          'class_ptr',
          'shared_ptr',
          'vector'
        )),
      optional(field('type_parameter', $.pointer_type_parameter))
    )),

    pointer_type_parameter: $ => seq(
      '<',
      $.type_specifier,
      alias(token(prec(1, '>')), '>'),
    ),

    // The type parameter is a string constant: `shape<"LINE"> line;`
    shape_type: $ => prec.right(seq(
      choice(
        'shape',
        ...['', 'dyn_'].map(x => `${x}dyn_shape`),
      ),
      optional(seq(
        '<',
        field('type_parameter', $.string_literal),
        alias(token(prec(1, '>')), '>'),
      )),
    )),

    // Class, struct and enum definitions, the closing semicolon is not mandatory
    _type_definition: $ => prec.right(seq(
      choice(
        $.class_specifier,
        $.struct_specifier,
        $.enum_specifier,
        alias($._modified_type_definition, $.declaration),
      ),
      optional(';'),
    )),

    _modified_type_definition: $ => seq(
      repeat1($._declaration_modifiers),
      field('type', choice($.class_specifier, $.struct_specifier, $.enum_specifier)),
    ),

    _nested_type_definition: $ => prec.right(seq(
      repeat($._declaration_modifiers),
      field('type', choice($.class_specifier, $.struct_specifier, $.enum_specifier)),
      optional(';'),
    )),

    alias_declaration: $ => seq(
      'using',
      field('name', $._type_identifier),
      '=',
      field('type', $.type_descriptor),
      ';',
    ),

    enum_specifier: $ => seq(
      'enum',
      choice(
        seq(
          field('name', $._type_identifier),
          optional(seq(':', field('underlying_type', $.primitive_type))),
          field('body', optional($.enumerator_list)),
        ),
        field('body', $.enumerator_list),
      ),
    ),

    enumerator_list: $ => seq(
      '{',
      repeat(seq($.enumerator, ',')),
      optional($.enumerator),
      '}',
    ),

    base_class_clause: $ => seq(
      ':',
      // Inheritance is always public, but the specifier may be written
      optional(alias(choice('public', 'private', 'protected'), $.storage_class_specifier)),
      $._type_identifier,
    ),

    struct_specifier: $ => prec.right(seq(
      'struct',
      choice(
        seq(
          field('name', $._type_identifier),
          optional(alias('final', $.virtual_specifier)),
          field('base_class', optional($.base_class_clause)),
          field('body', optional($.field_declaration_list)),
        ),
        field('body', $.field_declaration_list),
      ),
    )),

    class_specifier: $ => prec.right(seq(
      'class',
      choice(
        seq(
          field('name', $._type_identifier),
          optional(alias('final', $.virtual_specifier)),
          field('base_class', optional($.base_class_clause)),
          field('body', optional($.field_declaration_list)),
        ),
        field('body', $.field_declaration_list),
      ),
    )),

    field_declaration_list: $ => seq(
      '{',
      repeat($._field_declaration_list_item),
      '}',
    ),

    _field_declaration_list_item: $ => choice(
      $.field_declaration,
      alias($._nested_type_definition, $.field_declaration),
      alias($.inline_method_definition, $.function_definition),
      alias($.constructor_or_destructor_definition, $.function_definition),
      alias($.constructor_or_destructor_declaration, $.declaration),
      alias($.pure_virtual_method_declaration, $.field_declaration),
      $.friend_declaration,
      $.preproc_event,
      ';',
    ),

    // Every method is virtual by default, `final` / `override` may follow the parameter list
    virtual_specifier: _ => choice(
      'final',
      'override',
    ),

    // Abstract method: `int foo() = 0;`
    pure_virtual_clause: _ => seq('=', '0', ';'),

    inline_method_definition: $ => seq(
      $._declaration_specifiers,
      field('declarator', $._field_declarator),
      field('body', choice($.synchronized_statement, $.compound_statement)),
    ),

    pure_virtual_method_declaration: $ => seq(
      $._declaration_specifiers,
      field('declarator', alias($.function_field_declarator, $.function_declarator)),
      $.pure_virtual_clause,
    ),

    field_initializer_list: $ => seq(
      ':',
      commaSep1($.field_initializer),
    ),

    field_initializer: $ => prec(1, seq(
      $._field_identifier,
      $.argument_list,
    )),

    constructor_or_destructor_definition: $ => seq(
      repeat($._declaration_modifiers),
      field('declarator', alias($.constructor_or_destructor_declarator, $.function_declarator)),
      optional($.field_initializer_list),
      field('body', choice($.synchronized_statement, $.compound_statement)),
    ),

    constructor_or_destructor_declaration: $ => seq(
      repeat($._declaration_modifiers),
      field('declarator', alias($.constructor_or_destructor_declarator, $.function_declarator)),
      ';',
    ),

    constructor_or_destructor_declarator: $ => prec(1, seq(
      field('declarator', choice($._field_identifier, $.destructor_name)),
      field('parameters', $.parameter_list),
    )),

    destructor_name: $ => seq('~', $.identifier),

    friend_declaration: $ => seq(
      'friend', $._type_identifier, ';',
    ),

    field_declaration: $ => seq(
      $._declaration_specifiers,
      commaSep(seq(
        field('declarator', $._field_declarator),
        optional(seq('=', field('default_value', choice($.expression, $.initializer_list))))
      )),
      ';',
    ),

    enumerator: $ => seq(
      field('name', $.identifier),
      optional(seq('=', field('value', $.expression))),
    ),

    variadic_parameter: _ => '...',

    parameter_list: $ => seq(
      '(',
      choice(
        commaSep(choice(
          $.parameter_declaration,
          $.variadic_parameter,
          $.optional_parameter_declaration)),
        $.compound_statement,
      ),
      ')',
    ),

    _old_style_parameter_list: $ => seq(
      '(',
      commaSep(choice($.identifier, $.variadic_parameter)),
      ')',
    ),

    parameter_declaration: $ => seq(
      $._declaration_specifiers,
      optional(field('declarator', choice(
        $._declarator,
        $._abstract_declarator,
      ))),
    ),

    optional_parameter_declaration: $ => seq(
      $._declaration_specifiers,
      field('declarator', optional(choice($._declarator, $._abstract_declarator))),
      '=',
      field('default_value', $.expression),
    ),

    // Statements

    statement: $ => choice(
      $.case_statement,
      $._non_case_statement,
    ),

    _non_case_statement: $ => choice(
      $.labeled_statement,
      $.compound_statement,
      $.synchronized_statement,
      $.expression_statement,
      $.if_statement,
      $.switch_statement,
      $.do_statement,
      $.while_statement,
      $.for_statement,
      $.return_statement,
      $.break_statement,
      $.continue_statement,
      $.goto_statement,
      $.try_statement,
    ),

    labeled_statement: $ => seq(
      field('label', $._statement_identifier),
      ':',
      choice($.declaration, $.statement),
    ),

    expression_statement: $ => seq(
      optional($.expression),
      ';',
    ),

    if_statement: $ => prec.right(seq(
      'if',
      field('condition', $.parenthesized_expression),
      field('consequence', $.statement),
      optional(field('alternative', $.else_clause)),
    )),

    else_clause: $ => seq('else', $.statement),

    switch_statement: $ => seq(
      'switch',
      field('condition', $.parenthesized_expression),
      field('body', $.compound_statement),
    ),

    case_statement: $ => prec.right(seq(
      choice(
        seq('case', field('value', $.expression)),
        'default',
      ),
      ':',
      repeat(choice(
        $._non_case_statement,
        $.declaration,
      )),
    )),

    while_statement: $ => seq(
      'while',
      field('condition', $.parenthesized_expression),
      field('body', $.statement),
    ),

    do_statement: $ => seq(
      'do',
      field('body', $.statement),
      'while',
      field('condition', $.parenthesized_expression),
      ';',
    ),

    for_statement: $ => seq(
      'for',
      '(',
      $._for_statement_body,
      ')',
      field('body', $.statement),
    ),

    _for_statement_body: $ => seq(
      choice(
        field('initializer', $.declaration),
        seq(field('initializer', optional($.expression)), ';'),
      ),
      field('condition', optional($.expression)),
      ';',
      field('update', optional($.expression)),
    ),

    return_statement: $ => seq(
      'return',
      optional($.expression),
      ';',
    ),

    break_statement: _ => seq(
      'break', ';',
    ),

    continue_statement: _ => seq(
      'continue', ';',
    ),

    goto_statement: $ => seq(
      'goto',
      field('label', $._statement_identifier),
      ';',
    ),

    try_statement: $ => seq(
      'try',
      field('body', $.compound_statement),
      choice(
        seq($.catch_clause, optional($.finally_clause)),
        $.finally_clause,
      ),
    ),

    catch_clause: $ => seq(
      'catch',
      field('body', $.compound_statement),
    ),

    finally_clause: $ => seq(
      'finally',
      field('body', $.compound_statement),
    ),

    // Expressions

    expression: $ => choice(
      $._expression_not_binary,
      $.binary_expression,
    ),

    _expression_not_binary: $ => choice(
      $.conditional_expression,
      $.assignment_expression,
      $.unary_expression,
      $.update_expression,
      $.cast_expression,
      $.pointer_expression,
      $.sizeof_expression,
      $.subscript_expression,
      $.call_expression,
      $.field_expression,
      $.compound_literal_expression,
      $.new_expression,
      $.this,
      $.identifier,
      $.qualified_identifier,
      $.number_literal,
      $._string,
      $.true,
      $.false,
      $.null,
      $.char_literal,
      $.parenthesized_expression,
      $.extension_expression,
      $.dollar_parameter,
    ),

    dollar_parameter: _ => token(seq('$', choice(/[0-9]+/, /[a-zA-Z_][a-zA-Z0-9_]*/))),

    // Scope access for struct/class static members and enum values: Foo::bar, MyEnum::Value
    qualified_identifier: $ => seq(
      field('scope', choice($._type_identifier, $.primitive_type, $.pointer_type, $.shape_type)),
      '::',
      field('name', choice($.identifier, $.operator_name, $.qualified_identifier)),
    ),

    new_expression: $ => prec.right(PREC.CALL, seq(
      'new',
      field('type', $.type_specifier),
      optional(field('arguments', $.argument_list)),
    )),

    this: _ => 'this',

    _string: $ => prec.left(choice(
      $.string_literal,
      $.concatenated_string,
    )),

    conditional_expression: $ => prec.right(PREC.CONDITIONAL, seq(
      field('condition', $.expression),
      '?',
      optional(field('consequence', $.expression)),
      ':',
      field('alternative', $.expression),
    )),

    _assignment_left_expression: $ => choice(
      $.identifier,
      $.qualified_identifier,
      $.call_expression,
      $.field_expression,
      $.pointer_expression,
      $.subscript_expression,
      $.parenthesized_expression,
    ),

    assignment_expression: $ => prec.right(PREC.ASSIGNMENT, seq(
      field('left', $._assignment_left_expression),
      field('operator', choice(
        '=',
        '*=',
        '/=',
        '%=',
        '+=',
        '-=',
        '<<=',
        '>>=',
        '&=',
        '^=',
        '|=',
      )),
      field('right', $.expression),
    )),

    pointer_expression: $ => prec.left(PREC.CAST, seq(
      field('operator', choice('*', '&')),
      field('argument', $.expression),
    )),

    unary_expression: $ => prec.left(PREC.UNARY, seq(
      field('operator', choice('!', '~', '-', '+')),
      field('argument', $.expression),
    )),

    binary_expression: $ => {
      const table = [
        ['+', PREC.ADD],
        ['-', PREC.ADD],
        ['*', PREC.MULTIPLY],
        ['/', PREC.MULTIPLY],
        ['%', PREC.MULTIPLY],
        ['||', PREC.LOGICAL_OR],
        ['&&', PREC.LOGICAL_AND],
        ['|', PREC.INCLUSIVE_OR],
        ['^', PREC.EXCLUSIVE_OR],
        ['&', PREC.BITWISE_AND],
        ['==', PREC.EQUAL],
        ['!=', PREC.EQUAL],
        ['>', PREC.RELATIONAL],
        ['>=', PREC.RELATIONAL],
        ['<=', PREC.RELATIONAL],
        ['<', PREC.RELATIONAL],
        ['<<', PREC.SHIFT],
        ['>>', PREC.SHIFT],
      ];

      return choice(...table.map(([operator, precedence]) => {
        return prec.left(precedence, seq(
          field('left', $.expression),
          // @ts-ignore
          field('operator', operator),
          field('right', $.expression),
        ));
      }));
    },

    update_expression: $ => {
      const argument = field('argument', $.expression);
      const operator = field('operator', choice('--', '++'));
      return prec.right(PREC.UNARY, choice(
        seq(operator, argument),
        seq(argument, operator),
      ));
    },

    cast_expression: $ => prec(PREC.CAST, seq(
      '(',
      field('type', $.type_descriptor),
      ')',
      field('value', choice(
        $.expression,
        // Values can not be called, `(Foo)(bar)` is always a cast
        prec.dynamic(1, $.parenthesized_expression),
      )),
    )),

    type_descriptor: $ => seq(
      repeat($.type_qualifier),
      field('type', $.type_specifier),
      repeat($.type_qualifier),
      field('declarator', optional($._abstract_declarator)),
    ),

    sizeof_expression: $ => prec(PREC.SIZEOF, seq(
      'sizeof',
      choice(
        field('value', $.expression),
        seq('(', field('type', $.type_descriptor), ')'),
      ),
    )),

    subscript_expression: $ => prec(PREC.SUBSCRIPT, seq(
      field('argument', $.expression),
      '[',
      field('index', $.expression),
      ']',
    )),

    call_expression: $ => prec(PREC.CALL, seq(
      field('function', $.expression),
      field('arguments', $.argument_list),
    )),

    extension_expression: $ => seq('__extension__', $.expression),

    // The compound_statement is added to parse macros taking statements as arguments, e.g. MYFORLOOP(1, 10, i, { foo(i); bar(i); })
    argument_list: $ => seq('(', commaSep(choice($.expression, $.compound_statement)), ')'),

    field_expression: $ => seq(
      prec(PREC.FIELD, seq(
        field('argument', $.expression),
        field('operator', choice('.', '->')),
      )),
      field('field', alias(reserved('member', $.identifier), $.field_identifier)),
    ),

    compound_literal_expression: $ => seq(
      '(',
      field('type', $.type_descriptor),
      ')',
      field('value', $.initializer_list),
    ),

    parenthesized_expression: $ => seq(
      '(',
      choice($.expression, $.compound_statement),
      ')',
    ),

    initializer_list: $ => seq(
      '{',
      commaSep(choice(
        $.initializer_pair,
        $.expression,
        $.initializer_list,
      )),
      optional(','),
      '}',
    ),

    initializer_pair: $ => choice(
      seq(
        field('designator', repeat1(choice(
          $.subscript_designator,
          $.field_designator,
          $.subscript_range_designator,
        ))),
        '=',
        field('value', choice($.expression, $.initializer_list)),
      ),
      seq(
        field('designator', $._field_identifier),
        ':',
        field('value', choice($.expression, $.initializer_list)),
      ),
    ),

    subscript_designator: $ => seq('[', $.expression, ']'),

    subscript_range_designator: $ => seq('[', field('start', $.expression), '...', field('end', $.expression), ']'),

    field_designator: $ => seq('.', $._field_identifier),

    number_literal: _ => {
      const separator = '\'';
      const hex = /[0-9a-fA-F]/;
      const decimal = /[0-9]/;
      const hexDigits = seq(repeat1(hex), repeat(seq(separator, repeat1(hex))));
      const decimalDigits = seq(repeat1(decimal), repeat(seq(separator, repeat1(decimal))));
      return token(seq(
        optional(/[-\+]/),
        optional(choice(/0[xX]/, /0[bB]/)),
        choice(
          seq(
            choice(
              decimalDigits,
              seq(/0[bB]/, decimalDigits),
              seq(/0[xX]/, hexDigits),
            ),
            optional(seq('.', optional(hexDigits))),
          ),
          seq('.', decimalDigits),
        ),
        optional(seq(
          /[eEpP]/,
          optional(seq(
            optional(/[-\+]/),
            hexDigits,
          )),
        )),
        /[uUlLwWfFbBdD]*/,
      ));
    },

    char_literal: $ => seq(
      choice('L\'', 'u\'', 'U\'', 'u8\'', '\''),
      repeat1(choice(
        $.escape_sequence,
        alias(token.immediate(/[^\n']/), $.character),
      )),
      '\'',
    ),

    // Must concatenate at least 2 nodes, one of which must be a string_literal.
    // Identifier is added to parse macros that are strings, like PRIu64.
    concatenated_string: $ => prec.right(seq(
      choice(
        seq($.identifier, $.string_literal),
        seq($.string_literal, $.string_literal),
        seq($.string_literal, $.identifier),
      ),
      repeat(choice($.string_literal, $.identifier)),
    )),

    string_literal: $ => seq(
      choice('L"', 'u"', 'U"', 'u8"', '"'),
      repeat(choice(
        alias(token.immediate(prec(1, /[^\\"\n]+/)), $.string_content),
        $.escape_sequence,
      )),
      '"',
    ),

    escape_sequence: _ => token(prec(1, seq(
      '\\',
      choice(
        /[^xu0-7]/,
        /[0-7]{1,3}/,
        /x[0-9a-fA-F]{1,2}/,
        /u[0-9a-fA-F]{1,6}/,
      ),
    ))),

    true: _ => token(choice('TRUE', 'true')),
    false: _ => token(choice('FALSE', 'false')),
    null: _ => choice('NULL', 'nullptr'),

    identifier: _ =>
      /(\p{XID_Start}|\$|_|\\u[0-9A-Fa-f]{4}|\\U[0-9A-Fa-f]{8})(\p{XID_Continue}|\$|\\u[0-9A-Fa-f]{4}|\\U[0-9A-Fa-f]{8})*/,

    _type_identifier: $ => alias(
      $.identifier,
      $.type_identifier,
    ),
    _field_identifier: $ => alias($.identifier, $.field_identifier),
    _statement_identifier: $ => alias($.identifier, $.statement_identifier),

    // http://stackoverflow.com/questions/13014947/regex-to-match-a-c-style-multiline-comment/36328890#36328890
    comment: _ => token(choice(
      seq('//', /(\\+(.|\r?\n)|[^\\\n])*/),
      seq(
        '/*',
        /[^*]*\*+([^/*][^*]*\*+)*/,
        '/',
      ),
    )),
  },
});

/**
 * Creates a preprocessor regex rule
 *
 * @param {RegExp | Rule | string} command
 *
 * @returns {AliasRule}
 */
function preprocessor(command) {
  return alias(new RegExp('#[ \t]*' + command), '#' + command);
}

/**
 * Creates a rule to optionally match one or more of the rules separated by a comma
 *
 * @param {Rule} rule
 *
 * @returns {ChoiceRule}
 */
function commaSep(rule) {
  return optional(commaSep1(rule));
}

/**
 * Creates a rule to match one or more of the rules separated by a comma
 *
 * @param {Rule} rule
 *
 * @returns {SeqRule}
 */
function commaSep1(rule) {
  return seq(rule, repeat(seq(',', rule)));
}

module.exports.PREC = PREC;
module.exports.preprocessor = preprocessor;
module.exports.commaSep = commaSep;
module.exports.commaSep1 = commaSep1;
