================================================
Library includes and global qualifiers
================================================

#uses "myLib.ctl"
#uses "CtrlADO"

int a = 3;
const int b = 4;
global int c = 5;

---

(translation_unit
  (preproc_include
    path: (string_literal
      (string_content)))
  (preproc_include
    path: (string_literal
      (string_content)))
  (declaration
    type: (primitive_type)
    declarator: (init_declarator
      declarator: (identifier)
      value: (number_literal)))
  (declaration
    (type_qualifier)
    type: (primitive_type)
    declarator: (init_declarator
      declarator: (identifier)
      value: (number_literal)))
  (declaration
    (type_qualifier)
    type: (primitive_type)
    declarator: (init_declarator
      declarator: (identifier)
      value: (number_literal))))

================================================
Functions without return type
================================================

main()
{
  int a = 3;
  f(a);
  DebugN(a); //4 is output here
}

f (int &x)
{
  x = 4;
}

---

(translation_unit
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement
      (declaration
        type: (primitive_type)
        declarator: (init_declarator
          declarator: (identifier)
          value: (number_literal)))
      (expression_statement
        (call_expression
          function: (identifier)
          arguments: (argument_list
            (identifier))))
      (expression_statement
        (call_expression
          function: (identifier)
          arguments: (argument_list
            (identifier))))
      (comment)))
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list
        (parameter_declaration
          type: (primitive_type)
          declarator: (reference_declarator
            (identifier)))))
    body: (compound_statement
      (expression_statement
        (assignment_expression
          left: (identifier)
          right: (number_literal))))))

================================================
Default parameter with cast
================================================

myFunc(int a, string b = (string)TEST)
{
  DebugN("b="+b);
}

---

(translation_unit
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list
        (parameter_declaration
          type: (primitive_type)
          declarator: (identifier))
        (optional_parameter_declaration
          type: (primitive_type)
          declarator: (identifier)
          default_value: (cast_expression
            type: (type_descriptor
              type: (primitive_type))
            value: (identifier)))))
    body: (compound_statement
      (expression_statement
        (call_expression
          function: (identifier)
          arguments: (argument_list
            (binary_expression
              left: (string_literal
                (string_content))
              right: (identifier))))))))

================================================
Variadic parameters accessed by index
================================================

void subfunc(string prefix, ...)
{
  va_list parameters;
  int len = va_start(parameters);
  DebugN(prefix, va_arg(parameters));
  DebugN(prefix, parameters[1]);
  va_end(parameters);
}

---

(translation_unit
  (function_definition
    type: (primitive_type)
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list
        (parameter_declaration
          type: (primitive_type)
          declarator: (identifier))
        (variadic_parameter)))
    body: (compound_statement
      (declaration
        type: (primitive_type)
        declarator: (identifier))
      (declaration
        type: (primitive_type)
        declarator: (init_declarator
          declarator: (identifier)
          value: (call_expression
            function: (identifier)
            arguments: (argument_list
              (identifier)))))
      (expression_statement
        (call_expression
          function: (identifier)
          arguments: (argument_list
            (identifier)
            (call_expression
              function: (identifier)
              arguments: (argument_list
                (identifier))))))
      (expression_statement
        (call_expression
          function: (identifier)
          arguments: (argument_list
            (identifier)
            (subscript_expression
              argument: (identifier)
              index: (number_literal)))))
      (expression_statement
        (call_expression
          function: (identifier)
          arguments: (argument_list
            (identifier)))))))

================================================
Dollar parameters
================================================

const int DOLLAR = $1;

main()
{
  dpSet($Motor+".Reqdvalue:_original.._value", MOTOR_REQD);
}

---

(translation_unit
  (declaration
    (type_qualifier)
    type: (primitive_type)
    declarator: (init_declarator
      declarator: (identifier)
      value: (dollar_parameter)))
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement
      (expression_statement
        (call_expression
          function: (identifier)
          arguments: (argument_list
            (binary_expression
              left: (dollar_parameter)
              right: (string_literal
                (string_content)))
            (identifier)))))))

================================================
Synchronized function with lock variable
================================================

uint bar;
foo() synchronized (bar)
{
  //...
}

---

(translation_unit
  (declaration
    type: (primitive_type)
    declarator: (identifier))
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (synchronized_statement
      (parenthesized_declarator
        (identifier))
      (compound_statement
        (comment)))))

================================================
Synchronized block
================================================

foo()
{
  synchronized (bar)
  {
  }
}

---

(translation_unit
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement
      (synchronized_statement
        (parenthesized_declarator
          (identifier))
        (compound_statement)))))

================================================
Dynamic arrays
================================================

main()
{
   dyn_dyn_int dd_IntArray;
   dd_IntArray[1] = makeDynInt(1,2,3);
   DebugN(dd_IntArray[3][1]); //Output: 3
}

---

(translation_unit
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement
      (declaration
        type: (primitive_type)
        declarator: (identifier))
      (expression_statement
        (assignment_expression
          left: (subscript_expression
            argument: (identifier)
            index: (number_literal))
          right: (call_expression
            function: (identifier)
            arguments: (argument_list
              (number_literal)
              (number_literal)
              (number_literal)))))
      (expression_statement
        (call_expression
          function: (identifier)
          arguments: (argument_list
            (subscript_expression
              argument: (subscript_expression
                argument: (identifier)
                index: (number_literal))
              index: (number_literal)))))
      (comment))))

================================================
Type keyword as member name
================================================

main()
{
  m.time = 1;
}

---

(translation_unit
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement
      (expression_statement
        (assignment_expression
          left: (field_expression
            argument: (identifier)
            field: (field_identifier))
          right: (number_literal))))))

================================================
Mappings
================================================

main()
{
   mapping m;
   m["one"] = 1;
   m.one = 42;
   DebugN(root["c1"]["two"]);
}

---

(translation_unit
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement
      (declaration
        type: (primitive_type)
        declarator: (identifier))
      (expression_statement
        (assignment_expression
          left: (subscript_expression
            argument: (identifier)
            index: (string_literal
              (string_content)))
          right: (number_literal)))
      (expression_statement
        (assignment_expression
          left: (field_expression
            argument: (identifier)
            field: (field_identifier))
          right: (number_literal)))
      (expression_statement
        (call_expression
          function: (identifier)
          arguments: (argument_list
            (subscript_expression
              argument: (subscript_expression
                argument: (identifier)
                index: (string_literal
                  (string_content)))
              index: (string_literal
                (string_content)))))))))

================================================
Time arithmetic and string casts
================================================

main()
{
  time timeEnd=getCurrentTime();
  time timeStart= timeEnd-120;
  string s="Starttime: "+(string)timeStart+" Endtime: "+(string)timeEnd;
}

---

(translation_unit
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement
      (declaration
        type: (primitive_type)
        declarator: (init_declarator
          declarator: (identifier)
          value: (call_expression
            function: (identifier)
            arguments: (argument_list))))
      (declaration
        type: (primitive_type)
        declarator: (init_declarator
          declarator: (identifier)
          value: (binary_expression
            left: (identifier)
            right: (number_literal))))
      (declaration
        type: (primitive_type)
        declarator: (init_declarator
          declarator: (identifier)
          value: (binary_expression
            left: (binary_expression
              left: (binary_expression
                left: (string_literal
                  (string_content))
                right: (cast_expression
                  type: (type_descriptor
                    type: (primitive_type))
                  value: (identifier)))
              right: (string_literal
                (string_content)))
            right: (cast_expression
              type: (type_descriptor
                type: (primitive_type))
              value: (identifier))))))))

================================================
Unsigned bit pattern literal
================================================

bit32 b = 0x8FFFFFFFU;
unsigned f = 4294967295u;

---

(translation_unit
  (declaration
    type: (primitive_type)
    declarator: (init_declarator
      declarator: (identifier)
      value: (number_literal)))
  (declaration
    type: (primitive_type)
    declarator: (init_declarator
      declarator: (identifier)
      value: (number_literal))))

================================================
Switch on strings and constant expressions
================================================

main()
{
  switch(s)
  {
    case "a" + "b" :
    DebugN("a+b of a String");
    break;

    case 4.2 + 5.3 :
    break;

    default:
    DebugN("DEFAULT OF A STRING");
  }
}

---

(translation_unit
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement
      (switch_statement
        condition: (parenthesized_expression
          (identifier))
        body: (compound_statement
          (case_statement
            value: (binary_expression
              left: (string_literal
                (string_content))
              right: (string_literal
                (string_content)))
            (expression_statement
              (call_expression
                function: (identifier)
                arguments: (argument_list
                  (string_literal
                    (string_content)))))
            (break_statement))
          (case_statement
            value: (binary_expression
              left: (number_literal)
              right: (number_literal))
            (break_statement))
          (case_statement
            (expression_statement
              (call_expression
                function: (identifier)
                arguments: (argument_list
                  (string_literal
                    (string_content)))))))))))

================================================
Try, parameterless catch and finally
================================================

main()
{
  try
  {
    throw(makeError("", PRIO_SEVERE, ERR_PARAM, 54));
  }
  catch
  {
    dyn_errClass err = getLastException();
  }
  finally
  {
    DebugN("finally");
  }
}

---

(translation_unit
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement
      (try_statement
        body: (compound_statement
          (expression_statement
            (call_expression
              function: (identifier)
              arguments: (argument_list
                (call_expression
                  function: (identifier)
                  arguments: (argument_list
                    (string_literal)
                    (identifier)
                    (identifier)
                    (number_literal)))))))
        (catch_clause
          body: (compound_statement
            (declaration
              type: (primitive_type)
              declarator: (init_declarator
                declarator: (identifier)
                value: (call_expression
                  function: (identifier)
                  arguments: (argument_list))))))
        (finally_clause
          body: (compound_statement
            (expression_statement
              (call_expression
                function: (identifier)
                arguments: (argument_list
                  (string_literal
                    (string_content)))))))))))

================================================
Method call on a string literal
================================================

main()
{
  int len = "the string".length();
}

---

(translation_unit
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement
      (declaration
        type: (primitive_type)
        declarator: (init_declarator
          declarator: (identifier)
          value: (call_expression
            function: (field_expression
              argument: (string_literal
                (string_content))
              field: (field_identifier))
            arguments: (argument_list)))))))

================================================
Pointer and vector types
================================================

shared_ptr<int> object1;
class_ptr<void> object2;
vector< shared_ptr<MyObj> > myVec = makeVector();
int foo(shared_ptr<int> &ref_to_ptr) { }

---

(translation_unit
  (declaration
    type: (pointer_type
      type_parameter: (pointer_type_parameter
        (primitive_type)))
    declarator: (identifier))
  (declaration
    type: (pointer_type
      type_parameter: (pointer_type_parameter
        (primitive_type)))
    declarator: (identifier))
  (declaration
    type: (pointer_type
      type_parameter: (pointer_type_parameter
        (pointer_type
          type_parameter: (pointer_type_parameter
            (type_identifier)))))
    declarator: (init_declarator
      declarator: (identifier)
      value: (call_expression
        function: (identifier)
        arguments: (argument_list))))
  (function_definition
    type: (primitive_type)
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list
        (parameter_declaration
          type: (pointer_type
            type_parameter: (pointer_type_parameter
              (primitive_type)))
          declarator: (reference_declarator
            (identifier)))))
    body: (compound_statement)))

================================================
Member modifiers and methods without return type
================================================

class RotoValve : Valve
{
  public open() { position = 90; }
  public static int classId = 255;
  protected int position;
  ~RotoValve(){}
};

---

(translation_unit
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
        body: (compound_statement
          (expression_statement
            (assignment_expression
              left: (identifier)
              right: (number_literal)))))
      (field_declaration
        (storage_class_specifier)
        (storage_class_specifier)
        type: (primitive_type)
        declarator: (field_identifier)
        default_value: (number_literal))
      (field_declaration
        (storage_class_specifier)
        type: (primitive_type)
        declarator: (field_identifier))
      (function_definition
        declarator: (function_declarator
          declarator: (destructor_name
            (identifier))
          parameters: (parameter_list))
        body: (compound_statement)))))

================================================
Class event functions
================================================

class EventClass
{
  #event firstEvent()
  #event secondEvent(int value)
  void someFunction()
  {
    firstEvent();
  }
};

main()
{
  EventClass ec;
  classConnect(ec, EventClass::secondEvent, ec, EventClass::firstEvent);
}

---

(translation_unit
  (class_specifier
    name: (type_identifier)
    body: (field_declaration_list
      (preproc_event
        declarator: (function_declarator
          declarator: (identifier)
          parameters: (parameter_list)))
      (preproc_event
        declarator: (function_declarator
          declarator: (identifier)
          parameters: (parameter_list
            (parameter_declaration
              type: (primitive_type)
              declarator: (identifier)))))
      (function_definition
        type: (primitive_type)
        declarator: (function_declarator
          declarator: (field_identifier)
          parameters: (parameter_list))
        body: (compound_statement
          (expression_statement
            (call_expression
              function: (identifier)
              arguments: (argument_list)))))))
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement
      (declaration
        type: (type_identifier)
        declarator: (identifier))
      (expression_statement
        (call_expression
          function: (identifier)
          arguments: (argument_list
            (identifier)
            (qualified_identifier
              scope: (type_identifier)
              name: (identifier))
            (identifier)
            (qualified_identifier
              scope: (type_identifier)
              name: (identifier))))))))

================================================
Pure virtual, override and final methods
================================================

class Test
{
  public void abstractFunc() = 0;
  public void func() override { }
  public void func2() final { }
};

---

(translation_unit
  (class_specifier
    name: (type_identifier)
    body: (field_declaration_list
      (field_declaration
        (storage_class_specifier)
        type: (primitive_type)
        declarator: (function_declarator
          declarator: (field_identifier)
          parameters: (parameter_list))
        (pure_virtual_clause))
      (function_definition
        (storage_class_specifier)
        type: (primitive_type)
        declarator: (function_declarator
          declarator: (field_identifier)
          parameters: (parameter_list)
          (virtual_specifier))
        body: (compound_statement))
      (function_definition
        (storage_class_specifier)
        type: (primitive_type)
        declarator: (function_declarator
          declarator: (field_identifier)
          parameters: (parameter_list)
          (virtual_specifier))
        body: (compound_statement)))))

================================================
New expression without arguments
================================================

shared_ptr<Base> pb = new Base;

---

(translation_unit
  (declaration
    type: (pointer_type
      type_parameter: (pointer_type_parameter
        (type_identifier)))
    declarator: (init_declarator
      declarator: (identifier)
      value: (new_expression
        type: (type_identifier)))))

================================================
New expression with arguments
================================================

shared_ptr<Base> pb = new Base(1, 2, 3);

---

(translation_unit
  (declaration
    type: (pointer_type
      type_parameter: (pointer_type_parameter
        (type_identifier)))
    declarator: (init_declarator
      declarator: (identifier)
      value: (new_expression
        type: (type_identifier)
        arguments: (argument_list
          (number_literal)
          (number_literal)
          (number_literal))))))

================================================
New expression with a primitive type
================================================

main()
{
  m[1] = new int;
}

---

(translation_unit
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement
      (expression_statement
        (assignment_expression
          left: (subscript_expression
            argument: (identifier)
            index: (number_literal))
          right: (new_expression
            type: (primitive_type)))))))

================================================
New expression as argument
================================================

main()
{
  makeVector(new MyObj(1), new MyObj(2));
}

---

(translation_unit
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement
      (expression_statement
        (call_expression
          function: (identifier)
          arguments: (argument_list
            (new_expression
              type: (type_identifier)
              arguments: (argument_list
                (number_literal)))
            (new_expression
              type: (type_identifier)
              arguments: (argument_list
                (number_literal)))))))))

================================================
Shape type with object type
================================================

main()
{
  shape<"LINE"> line;
}

---

(translation_unit
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement
      (declaration
        type: (shape_type
          type_parameter: (string_literal
            (string_content)))
        declarator: (identifier)))))

================================================
Shape type without object type
================================================

main()
{
  shape line;
}

---

(translation_unit
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement
      (declaration
        type: (shape_type)
        declarator: (identifier)))))

================================================
Reserved type name as member and scope
================================================

main()
{
  m.shape = 1;
  vector::isEmpty(v);
}

---

(translation_unit
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement
      (expression_statement
        (assignment_expression
          left: (field_expression
            argument: (identifier)
            field: (field_identifier))
          right: (number_literal)))
      (expression_statement
        (call_expression
          function: (qualified_identifier
            scope: (pointer_type)
            name: (identifier))
          arguments: (argument_list
            (identifier)))))))

================================================
Shared pointer without type parameter
================================================

main()
{
  shared_ptr katja;
}

---

(translation_unit
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement
      (declaration
        type: (pointer_type)
        declarator: (identifier)))))

================================================
Type alias
================================================

using myInt = int;
using MyVec = vector< shared_ptr<SomeClass> >;

---

(translation_unit
  (alias_declaration
    name: (type_identifier)
    type: (type_descriptor
      type: (primitive_type)))
  (alias_declaration
    name: (type_identifier)
    type: (type_descriptor
      type: (pointer_type
        type_parameter: (pointer_type_parameter
          (pointer_type
            type_parameter: (pointer_type_parameter
              (type_identifier))))))))

================================================
Synchronized function without return type
================================================

synchronized foo()
{
}

---

(translation_unit
  (function_definition
    (storage_class_specifier)
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement)))

================================================
Try and finally without catch
================================================

foo()
{
  try
  {
  }
  finally
  {
  }
}

---

(translation_unit
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement
      (try_statement
        body: (compound_statement)
        (finally_clause
          body: (compound_statement))))))

================================================
Final class
================================================

class FinalClass final
{
};

---

(translation_unit
  (class_specifier
    name: (type_identifier)
    (virtual_specifier)
    body: (field_declaration_list)))

================================================
Short unicode escape sequence
================================================

string s = "\u40";

---

(translation_unit
  (declaration
    type: (primitive_type)
    declarator: (init_declarator
      declarator: (identifier)
      value: (string_literal
        (escape_sequence)))))

================================================
Operator method
================================================

class Point
{
  public Point operator+(int x) { }
};

---

(translation_unit
  (class_specifier
    name: (type_identifier)
    body: (field_declaration_list
      (function_definition
        (storage_class_specifier)
        type: (type_identifier)
        declarator: (function_declarator
          declarator: (operator_name)
          parameters: (parameter_list
            (parameter_declaration
              type: (primitive_type)
              declarator: (identifier))))
        body: (compound_statement)))))

================================================
Reference to an operator method
================================================

main()
{
  callFunction(object, Class::operator+, 123);
}

---

(translation_unit
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement
      (expression_statement
        (call_expression
          function: (identifier)
          arguments: (argument_list
            (identifier)
            (qualified_identifier
              scope: (type_identifier)
              name: (operator_name))
            (number_literal)))))))

================================================
Empty statement
================================================

main()
{
  while (foo) ;
}

---

(translation_unit
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement
      (while_statement
        condition: (parenthesized_expression
          (identifier))
        body: (expression_statement)))))

================================================
Class and enum without closing semicolon
================================================

class A { int a; }
A v;
enum E { X }
void f() { }

---

(translation_unit
  (class_specifier
    name: (type_identifier)
    body: (field_declaration_list
      (field_declaration
        type: (primitive_type)
        declarator: (field_identifier))))
  (declaration
    type: (type_identifier)
    declarator: (identifier))
  (enum_specifier
    name: (type_identifier)
    body: (enumerator_list
      (enumerator
        name: (identifier))))
  (function_definition
    type: (primitive_type)
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement)))

================================================
Base class with access specifier
================================================

class RestService : public IRestService { };

---

(translation_unit
  (class_specifier
    name: (type_identifier)
    base_class: (base_class_clause
      (storage_class_specifier)
      (type_identifier))
    body: (field_declaration_list)))

================================================
Panel property, event and trailing comment
================================================

#uses "x.ctl" // comment
#property color myColor
#property int Width
#event deleteClicked(uint index)

---

(translation_unit
  (preproc_include
    path: (string_literal
      (string_content)))
  (comment)
  (preproc_property
    type: (type_identifier)
    name: (identifier))
  (preproc_property
    type: (primitive_type)
    name: (identifier))
  (preproc_event
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list
        (parameter_declaration
          type: (primitive_type)
          declarator: (identifier))))))

================================================
Class event without parameter list
================================================

class E
{
  #event a
  #event b(int x) // comment
  Foo c() { }
};

---

(translation_unit
  (class_specifier
    name: (type_identifier)
    body: (field_declaration_list
      (preproc_event
        declarator: (identifier))
      (preproc_event
        declarator: (function_declarator
          declarator: (identifier)
          parameters: (parameter_list
            (parameter_declaration
              type: (primitive_type)
              declarator: (identifier)))))
      (comment)
      (function_definition
        type: (type_identifier)
        declarator: (function_declarator
          declarator: (field_identifier)
          parameters: (parameter_list))
        body: (compound_statement)))))

================================================
Nested class with access specifier
================================================

class Outer
{
  public class Inner { int x; };
};

---

(translation_unit
  (class_specifier
    name: (type_identifier)
    body: (field_declaration_list
      (field_declaration
        (storage_class_specifier)
        type: (class_specifier
          name: (type_identifier)
          body: (field_declaration_list
            (field_declaration
              type: (primitive_type)
              declarator: (field_identifier))))))))

================================================
This and method named throw
================================================

class MsaException
{
  public void throw() { this.x = 1; }
};

---

(translation_unit
  (class_specifier
    name: (type_identifier)
    body: (field_declaration_list
      (function_definition
        (storage_class_specifier)
        type: (primitive_type)
        declarator: (function_declarator
          declarator: (field_identifier)
          parameters: (parameter_list))
        body: (compound_statement
          (expression_statement
            (assignment_expression
              left: (field_expression
                argument: (this)
                field: (field_identifier))
              right: (number_literal))))))))

================================================
Call of a base class operator method
================================================

class D : B
{
  public bool operator==(int x) { return B::operator==(x); }
};

---

(translation_unit
  (class_specifier
    name: (type_identifier)
    base_class: (base_class_clause
      (type_identifier))
    body: (field_declaration_list
      (function_definition
        (storage_class_specifier)
        type: (primitive_type)
        declarator: (function_declarator
          declarator: (operator_name)
          parameters: (parameter_list
            (parameter_declaration
              type: (primitive_type)
              declarator: (identifier))))
        body: (compound_statement
          (return_statement
            (call_expression
              function: (qualified_identifier
                scope: (type_identifier)
                name: (operator_name))
              arguments: (argument_list
                (identifier)))))))))

================================================
Scope access on built-in type
================================================

main()
{
  mapping::isEmpty(m);
}

---

(translation_unit
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement
      (expression_statement
        (call_expression
          function: (qualified_identifier
            scope: (primitive_type)
            name: (identifier))
          arguments: (argument_list
            (identifier)))))))

================================================
Casts to user defined types
================================================

main()
{
  x = (Foo)bar(1);
  x = (Foo)(y);
  x = (a) - b;
}

---

(translation_unit
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement
      (expression_statement
        (assignment_expression
          left: (identifier)
          right: (cast_expression
            type: (type_descriptor
              type: (type_identifier))
            value: (call_expression
              function: (identifier)
              arguments: (argument_list
                (number_literal))))))
      (expression_statement
        (assignment_expression
          left: (identifier)
          right: (cast_expression
            type: (type_descriptor
              type: (type_identifier))
            value: (parenthesized_expression
              (identifier)))))
      (expression_statement
        (assignment_expression
          left: (identifier)
          right: (binary_expression
            left: (parenthesized_expression
              (identifier))
            right: (identifier)))))))

================================================
Nested type parameters without space
================================================

main()
{
  vector<shared_ptr<X>> v;
}

---

(translation_unit
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement
      (declaration
        type: (pointer_type
          type_parameter: (pointer_type_parameter
            (pointer_type
              type_parameter: (pointer_type_parameter
                (type_identifier)))))
        declarator: (identifier)))))

================================================
Modifier without return type
================================================

static f(int a) { }
private global int c;

---

(translation_unit
  (function_definition
    (storage_class_specifier)
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list
        (parameter_declaration
          type: (primitive_type)
          declarator: (identifier))))
    body: (compound_statement))
  (declaration
    (storage_class_specifier)
    (type_qualifier)
    type: (primitive_type)
    declarator: (identifier)))

================================================
Escape sequences
================================================

main() { s = "\u40 \u1F600 \x7Bz \0 \377 \""; }

---

(translation_unit
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement
      (expression_statement
        (assignment_expression
          left: (identifier)
          right: (string_literal
            (escape_sequence)
            (string_content)
            (escape_sequence)
            (string_content)
            (escape_sequence)
            (string_content)
            (escape_sequence)
            (string_content)
            (escape_sequence)
            (string_content)
            (escape_sequence)))))))

================================================
Method call on a new expression
================================================

main()
{
  new Foo(1).bar();
}

---

(translation_unit
  (function_definition
    declarator: (function_declarator
      declarator: (identifier)
      parameters: (parameter_list))
    body: (compound_statement
      (expression_statement
        (call_expression
          function: (field_expression
            argument: (new_expression
              type: (type_identifier)
              arguments: (argument_list
                (number_literal)))
            field: (field_identifier))
          arguments: (argument_list))))))
