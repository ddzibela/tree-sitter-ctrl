[
  (for_statement)
  (if_statement)
  (while_statement)
  (do_statement)
  (switch_statement)
  (case_statement)
  (function_definition)
  (struct_specifier)
  (class_specifier)
  (enum_specifier)
  (comment)
  (initializer_list)
  (preproc_include)+
  (try_statement)
  (catch_clause)
  (finally_clause)
] @fold

(compound_statement
  (compound_statement) @fold)
