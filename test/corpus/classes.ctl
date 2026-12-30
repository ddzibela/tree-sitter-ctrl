================================================
Inheritance
================================================

class Base{
  public Base(int value) { return; }
};

class Derived : Base
{
  public Derived() : Base(123) { return; }
};

---

(translation_unit
  (class_specifier
    name: (type_identifier)
    body: (field_declaration_list
      (function_definition
      (storage_class_specifier)
        declarator: (function_declarator
          declarator: (field_identifier)
          parameters: (parameter_list
            (parameter_declaration
              type: (primitive_type)
              declarator: (identifier))))
        body: (compound_statement
          (return_statement)))))
  (class_specifier
    name: (type_identifier)
    base_class: (base_class_clause
      (type_identifier))
    body: (field_declaration_list
      (function_definition
      (storage_class_specifier)
        declarator: (function_declarator
          declarator: (field_identifier)
          parameters: (parameter_list))
        (field_initializer_list
          (field_initializer
            (field_identifier)
            (argument_list
              (number_literal))))
        body: (compound_statement
          (return_statement))))))

================================================
Access operator
================================================

class A;
class B
{
  public static int foo() { return 255; }
  bool bar()
  {
  	return A::bar();
  }
};

function_ptr ptr_foo = B::foo;


---

(translation_unit
  (class_specifier
    name: (type_identifier))
  (class_specifier
    name: (type_identifier)
    body: (field_declaration_list
      (function_definition
        (storage_class_specifier)
        (storage_class_specifier)
        type: (primitive_type)
        declarator: (function_declarator
          declarator: (field_identifier)
          parameters: (parameter_list))
        body: (compound_statement
          (return_statement
            (number_literal))))
      (function_definition
        type: (primitive_type)
        declarator: (function_declarator
          declarator: (field_identifier)
          parameters: (parameter_list))
        body: (compound_statement
          (return_statement
            (call_expression
              function: (qualified_identifier
                scope: (type_identifier)
                name: (identifier))
              arguments: (argument_list)))))))
  (declaration
    type: (primitive_type)
    declarator: (init_declarator
      declarator: (identifier)
      value: (qualified_identifier
        scope: (type_identifier)
        name: (identifier)))))
