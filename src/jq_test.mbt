///|
fn run(filter : String, input : String) -> Array[String] {
  @jq.run_string(filter, input) catch {
    @jq.JqError::JqError(msg) => ["ERROR: " + msg]
  }
}

///|
test "identity" {
  debug_inspect(run(".", "42"), content="[\"42\"]")
  debug_inspect(run(".", "\"hello\""), content="[\"\\\"hello\\\"\"]")
  debug_inspect(
    run(".", "{\"a\":1}"),
    content=(
      #|["{\"a\":1}"]
    ),
  )
}

///|
test "field access" {
  debug_inspect(
    run(".foo", "{\"foo\":42}"),
    content=(
      #|["42"]
    ),
  )
  debug_inspect(
    run(".foo.bar", "{\"foo\":{\"bar\":1}}"),
    content=(
      #|["1"]
    ),
  )
}

///|
test "array index" {
  debug_inspect(
    run(".[0]", "[10,20,30]"),
    content=(
      #|["10"]
    ),
  )
  debug_inspect(
    run(".[-1]", "[10,20,30]"),
    content=(
      #|["30"]
    ),
  )
}

///|
test "iterate" {
  debug_inspect(
    run(".[]", "[1,2,3]"),
    content=(
      #|["1", "2", "3"]
    ),
  )
}

///|
test "pipe" {
  debug_inspect(
    run(".foo | .bar", "{\"foo\":{\"bar\":99}}"),
    content=(
      #|["99"]
    ),
  )
}

///|
test "comma" {
  debug_inspect(
    run(".foo, .bar", "{\"foo\":1,\"bar\":2}"),
    content=(
      #|["1", "2"]
    ),
  )
}

///|
test "literals" {
  debug_inspect(
    run("null", "0"),
    content=(
      #|["null"]
    ),
  )
  debug_inspect(
    run("true", "0"),
    content=(
      #|["true"]
    ),
  )
  debug_inspect(
    run("42", "0"),
    content=(
      #|["42"]
    ),
  )
  debug_inspect(
    run("\"hello\"", "0"),
    content=(
      #|["\"hello\""]
    ),
  )
}

///|
test "array construct" {
  debug_inspect(
    run("[.foo, .bar]", "{\"foo\":1,\"bar\":2}"),
    content=(
      #|["[1,2]"]
    ),
  )
}

///|
test "object construct" {
  debug_inspect(
    run("{a: .foo}", "{\"foo\":42}"),
    content=(
      #|["{\"a\":42}"]
    ),
  )
}

///|
test "arithmetic" {
  debug_inspect(
    run(". + 1", "2"),
    content=(
      #|["3"]
    ),
  )
  debug_inspect(
    run(". * 2", "3"),
    content=(
      #|["6"]
    ),
  )
  debug_inspect(
    run(". - 1", "5"),
    content=(
      #|["4"]
    ),
  )
  debug_inspect(
    run("10 / 2", "0"),
    content=(
      #|["5"]
    ),
  )
}

///|
test "comparison" {
  debug_inspect(
    run(". == 1", "1"),
    content=(
      #|["true"]
    ),
  )
  debug_inspect(
    run(". > 1", "2"),
    content=(
      #|["true"]
    ),
  )
  debug_inspect(
    run(". < 1", "0"),
    content=(
      #|["true"]
    ),
  )
}

///|
test "if-then-else" {
  debug_inspect(
    run("if . > 0 then \"pos\" else \"neg\" end", "1"),
    content=(
      #|["\"pos\""]
    ),
  )
  debug_inspect(
    run("if . > 0 then \"pos\" else \"neg\" end", "-1"),
    content=(
      #|["\"neg\""]
    ),
  )
}

///|
test "length" {
  debug_inspect(
    run("length", "[1,2,3]"),
    content=(
      #|["3"]
    ),
  )
  debug_inspect(
    run("length", "\"hello\""),
    content=(
      #|["5"]
    ),
  )
  debug_inspect(
    run("length", "{\"a\":1,\"b\":2}"),
    content=(
      #|["2"]
    ),
  )
}

///|
test "keys and values" {
  debug_inspect(
    run("keys", "{\"a\":1,\"b\":2}"),
    content=(
      #|["[\"a\",\"b\"]"]
    ),
  )
  debug_inspect(
    run("values", "{\"a\":1,\"b\":2}"),
    content=(
      #|["{\"a\":1,\"b\":2}"]
    ),
  )
}

///|
test "type" {
  debug_inspect(
    run("type", "42"),
    content=(
      #|["\"number\""]
    ),
  )
  debug_inspect(
    run("type", "\"s\""),
    content=(
      #|["\"string\""]
    ),
  )
  debug_inspect(
    run("type", "null"),
    content=(
      #|["\"null\""]
    ),
  )
}

///|
test "select" {
  debug_inspect(
    run("[.[] | select(. > 2)]", "[1,2,3,4,5]"),
    content=(
      #|["[3,4,5]"]
    ),
  )
}

///|
test "map" {
  debug_inspect(
    run("map(. * 2)", "[1,2,3]"),
    content=(
      #|["[2,4,6]"]
    ),
  )
}

///|
test "add" {
  debug_inspect(
    run("add", "[1,2,3]"),
    content=(
      #|["6"]
    ),
  )
}

///|
test "sort" {
  debug_inspect(
    run("sort", "[3,1,2]"),
    content=(
      #|["[1,2,3]"]
    ),
  )
}

///|
test "reverse" {
  debug_inspect(
    run("reverse", "[1,2,3]"),
    content=(
      #|["[3,2,1]"]
    ),
  )
}

///|
test "unique" {
  debug_inspect(
    run("unique", "[1,2,1,3,2]"),
    content=(
      #|["[1,2,3]"]
    ),
  )
}

///|
test "flatten" {
  debug_inspect(
    run("flatten", "[[1,2],[3,[4]]]"),
    content=(
      #|["[1,2,3,4]"]
    ),
  )
}

///|
test "range" {
  debug_inspect(
    run("[range(3)]", "null"),
    content=(
      #|["[0,1,2]"]
    ),
  )
  debug_inspect(
    run("[range(1;4)]", "null"),
    content=(
      #|["[1,2,3]"]
    ),
  )
}

///|
test "reduce" {
  debug_inspect(
    run("reduce .[] as $x (0; . + $x)", "[1,2,3,4]"),
    content=(
      #|["10"]
    ),
  )
}

///|
test "variable binding" {
  debug_inspect(
    run(".foo as $x | .bar + $x", "{\"foo\":10,\"bar\":20}"),
    content=(
      #|["30"]
    ),
  )
}

///|
test "def" {
  debug_inspect(
    run("def double: . * 2; [.[] | double]", "[1,2,3]"),
    content=(
      #|["[2,4,6]"]
    ),
  )
}

///|
test "try" {
  debug_inspect(
    run("[.[] | try .foo]", "[{\"foo\":1},{},2]"),
    content=(
      #|["[1,null]"]
    ),
  )
}

///|
test "recursive descent" {
  debug_inspect(
    run("[.. | numbers]", "{\"a\":{\"b\":1},\"c\":2}"),
    content=(
      #|["[1,2]"]
    ),
  )
}

///|
test "string operations" {
  debug_inspect(
    run("split(\",\")", "\"a,b,c\""),
    content=(
      #|["[\"a\",\"b\",\"c\"]"]
    ),
  )
  debug_inspect(
    run("join(\"-\")", "[\"a\",\"b\",\"c\"]"),
    content=(
      #|["\"a-b-c\""]
    ),
  )
  debug_inspect(
    run("ascii_upcase", "\"hello\""),
    content=(
      #|["\"HELLO\""]
    ),
  )
  debug_inspect(
    run("ascii_downcase", "\"HELLO\""),
    content=(
      #|["\"hello\""]
    ),
  )
}

///|
test "to_entries and from_entries" {
  debug_inspect(
    run("[to_entries[] | .key]", "{\"a\":1,\"b\":2}"),
    content=(
      #|["[\"a\",\"b\"]"]
    ),
  )
}

///|
test "has" {
  debug_inspect(
    run("has(\"foo\")", "{\"foo\":1}"),
    content=(
      #|["true"]
    ),
  )
  debug_inspect(
    run("has(\"bar\")", "{\"foo\":1}"),
    content=(
      #|["false"]
    ),
  )
}

///|
test "contains" {
  debug_inspect(
    run("contains([2,3])", "[1,2,3,4]"),
    content=(
      #|["true"]
    ),
  )
  debug_inspect(
    run("contains([5])", "[1,2,3]"),
    content=(
      #|["false"]
    ),
  )
}

///|
test "startswith and endswith" {
  debug_inspect(
    run("startswith(\"he\")", "\"hello\""),
    content=(
      #|["true"]
    ),
  )
  debug_inspect(
    run("endswith(\"lo\")", "\"hello\""),
    content=(
      #|["true"]
    ),
  )
}

///|
test "any and all" {
  debug_inspect(
    run("any(. > 3)", "[1,2,3,4]"),
    content=(
      #|["true"]
    ),
  )
  debug_inspect(
    run("all(. > 0)", "[1,2,3]"),
    content=(
      #|["true"]
    ),
  )
  debug_inspect(
    run("all(. > 1)", "[1,2,3]"),
    content=(
      #|["false"]
    ),
  )
}

///|
test "min and max" {
  debug_inspect(
    run("min", "[3,1,2]"),
    content=(
      #|["1"]
    ),
  )
  debug_inspect(
    run("max", "[3,1,2]"),
    content=(
      #|["3"]
    ),
  )
}

///|
test "tostring and tonumber" {
  debug_inspect(
    run("tostring", "42"),
    content=(
      #|["\"42\""]
    ),
  )
  debug_inspect(
    run("tonumber", "\"42\""),
    content=(
      #|["42"]
    ),
  )
}

///|
test "not" {
  debug_inspect(
    run("not", "true"),
    content=(
      #|["false"]
    ),
  )
  debug_inspect(
    run("not", "false"),
    content=(
      #|["true"]
    ),
  )
  debug_inspect(
    run("not", "null"),
    content=(
      #|["true"]
    ),
  )
}

///|
test "object shorthand" {
  debug_inspect(
    run("{foo}", "{\"foo\":42}"),
    content=(
      #|["{\"foo\":42}"]
    ),
  )
}

///|
test "sort_by" {
  debug_inspect(
    run(
      "sort_by(.age)", "[{\"name\":\"b\",\"age\":2},{\"name\":\"a\",\"age\":1}]",
    ),
    content=(
      #|["[{\"name\":\"a\",\"age\":1},{\"name\":\"b\",\"age\":2}]"]
    ),
  )
}

///|
test "group_by" {
  debug_inspect(
    run("group_by(.a)", "[{\"a\":1},{\"a\":2},{\"a\":1}]"),
    content=(
      #|["[[{\"a\":1},{\"a\":1}],[{\"a\":2}]]"]
    ),
  )
}

///|
test "empty" {
  debug_inspect(
    run("[1, empty, 2]", "null"),
    content=(
      #|["[1,2]"]
    ),
  )
}

///|
test "limit" {
  debug_inspect(
    run("[limit(2; .[])]", "[1,2,3,4,5]"),
    content=(
      #|["[1,2]"]
    ),
  )
}

///|
test "first and last" {
  debug_inspect(
    run("first(.[])", "[1,2,3]"),
    content=(
      #|["1"]
    ),
  )
  debug_inspect(
    run("last(.[])", "[1,2,3]"),
    content=(
      #|["3"]
    ),
  )
}

///|
test "and or" {
  debug_inspect(
    run("true and false", "null"),
    content=(
      #|["false"]
    ),
  )
  debug_inspect(
    run("true or false", "null"),
    content=(
      #|["true"]
    ),
  )
}

///|
test "tojson and fromjson" {
  debug_inspect(
    run("tojson", "[1,2]"),
    content=(
      #|["\"[1,2]\""]
    ),
  )
  debug_inspect(
    run("fromjson", "\"[1,2]\""),
    content=(
      #|["[1,2]"]
    ),
  )
}

///|
test "abs floor ceil round" {
  debug_inspect(
    run("abs", "-5"),
    content=(
      #|["5"]
    ),
  )
  debug_inspect(
    run("floor", "3.7"),
    content=(
      #|["3"]
    ),
  )
  debug_inspect(
    run("ceil", "3.2"),
    content=(
      #|["4"]
    ),
  )
  debug_inspect(
    run("round", "3.5"),
    content=(
      #|["4"]
    ),
  )
}

///|
test "ltrimstr and rtrimstr" {
  debug_inspect(
    run("ltrimstr(\"he\")", "\"hello\""),
    content=(
      #|["\"llo\""]
    ),
  )
  debug_inspect(
    run("rtrimstr(\"lo\")", "\"hello\""),
    content=(
      #|["\"hel\""]
    ),
  )
}

///|
test "string addition" {
  debug_inspect(
    run(". + \" world\"", "\"hello\""),
    content=(
      #|["\"hello world\""]
    ),
  )
}

///|
test "array addition" {
  debug_inspect(
    run(". + [4,5]", "[1,2,3]"),
    content=(
      #|["[1,2,3,4,5]"]
    ),
  )
}

///|
test "object addition" {
  debug_inspect(
    run(". + {\"b\":2}", "{\"a\":1}"),
    content=(
      #|["{\"a\":1,\"b\":2}"]
    ),
  )
}

///|
test "null propagation" {
  debug_inspect(
    run(".foo", "null"),
    content=(
      #|["null"]
    ),
  )
  debug_inspect(
    run(".foo.bar", "{\"foo\":null}"),
    content=(
      #|["null"]
    ),
  )
}

///|
test "optional field" {
  debug_inspect(
    run(".foo?", "42"),
    content=(
      #|[]
    ),
  )
  debug_inspect(
    run("[.[]?]", "42"),
    content=(
      #|["[]"]
    ),
  )
}

///|
test "nested array construct" {
  debug_inspect(
    run("[.[] | . * 2]", "[1,2,3]"),
    content=(
      #|["[2,4,6]"]
    ),
  )
}

///|
test "numbers" {
  debug_inspect(
    run("[.. | numbers]", "{\"a\":{\"b\":1,\"c\":[2,3]},\"d\":4}"),
    content=(
      #|["[1,2,3,4]"]
    ),
  )
}
