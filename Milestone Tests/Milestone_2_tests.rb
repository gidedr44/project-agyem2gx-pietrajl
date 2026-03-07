require_relative '../Runtime'
require_relative '../Evaluator'
require_relative '../Nodes'
require_relative '../Token'
require_relative '../Lexer'
require_relative '../Parser'

$passed = 0
$failed = 0

def assert_equal(expected, actual, label)
  if expected == actual
    puts "  PASS  #{label}"
    $passed += 1
  else
    puts "  FAIL  #{label}"
    puts "        expected : #{expected.inspect}"
    puts "        actual   : #{actual.inspect}"
    $failed += 1
  end
end

def assert_raises(label, &block)
  block.call
  puts "  FAIL  #{label}  — expected an exception, none raised"
  $failed += 1
rescue => e
  puts "  PASS  #{label}"
  puts "        error    : #{e.message}"
  $passed += 1
end

# Helper: lex + parse + evaluate an entire source program.
# Returns the primitive result of the last executed statement.
def run(source, runtime = nil)
  runtime ||= Runtime.new
  tokens  = Lexer.new(source).tokenize
  ast     = Parser.new(tokens).parse
  ast.visit(Evaluator.new(runtime))
end


puts "\n" + "═" * 65
puts " SECTION 1 — ARITHMETIC"
puts "═" * 65

puts "\n--- print 5 + 2 ---"
run("print 5 + 2")
inner = run("5 + 2")
assert_equal 7, inner.raw_value, "5 + 2 = 7"

puts "\n--- print 10 * 6 - 10 % 4 ---"
run("print 10 * 6 - 10 % 4")
inner = run("10 * 6 - 10 % 4")
assert_equal 58, inner.raw_value, "10 * 6 - 10 % 4 = 58"

puts "\n--- print (5 + 2) * 3 % 4 ---"
run("print (5 + 2) * 3 % 4")
inner = run("(5 + 2) * 3 % 4")
assert_equal 1, inner.raw_value, "(5 + 2) * 3 % 4 = 1"

puts "\n--- print ~6 ---"
run("print ~6")
inner = run("~6")
assert_equal(-7, inner.raw_value, "~6 = -7")

puts "\n--- print 2 ** 9 ---"
run("print 2 ** 9")
inner = run("2 ** 9")
assert_equal 512, inner.raw_value, "2 ** 9 = 512"

puts "\n--- print 45 & ---(1 + 3) ---"
# (1+3)=4, -(4)=-4, -(-4)=4, -(4)=-4 → 45 & -4 = 44
run("print 45 & ---(1 + 3)")
inner = run("45 & ---(1 + 3)")
assert_equal 44, inner.raw_value, "45 & ---(1 + 3) = 44"

puts "\n--- block: print 5+2; print 2**9; 9 << 1 — final value = last statement ---"
result = run("print 5 + 2; print 2 ** 9; 9 << 1")
assert_equal 18, result.raw_value, "block final value is 9 << 1 = 18"


puts "\n" + "═" * 65
puts " SECTION 2 — LOGIC"
puts "═" * 65

puts "\n--- print 8 >= 7 + 1 ---"
run("print 8 >= 7 + 1")
inner = run("8 >= 7 + 1")
assert_equal true, inner.raw_value, "8 >= 7 + 1 = true"

puts "\n--- print !!!!false ---"
run("print !!!!false")
inner = run("!!!!false")
assert_equal false, inner.raw_value, "!!!!false = false"

puts "\n--- print true || !false ---"
run("print true || !false")
inner = run("true || !false")
assert_equal true, inner.raw_value, "true || !false = true"

puts "\n--- print (5 > 3) && !(2 > 8) ---"
run("print (5 > 3) && !(2 > 8)")
inner = run("(5 > 3) && !(2 > 8)")
assert_equal true, inner.raw_value, "(5 > 3) && !(2 > 8) = true"


puts "\n" + "═" * 65
puts " SECTION 3 — VARIABLES"
puts "═" * 65

puts "\n--- x = 5; print x + x * x ---"
run("x = 5; print x + x * x")
rt = Runtime.new
run("x = 5", rt)
inner = run("x + x * x", rt)
assert_equal 30, inner.raw_value, "x=5: x + x * x = 30"

puts "\n--- x = 999; print x ---"
run("x = 5; x = 999; print x")
rt = Runtime.new
run("x = 5", rt)
run("x = 999", rt)
inner = run("x", rt)
assert_equal 999, inner.raw_value, "x reassigned to 999"

puts "\n--- all together as one block ---"
result = run("x = 5; print x + x * x; x = 999; print x")
# Last statement is `print x` which returns Null_Primitive
assert_equal nil, result.raw_value, "block ending in print returns nil (Null_Primitive)"
result2 = run("x = 5; x + x * x")
assert_equal 30, result2.raw_value, "block ending in expression returns expression value"


puts "\n" + "═" * 65
puts " SECTION 4 — MIXED PRECEDENCE"
puts "═" * 65

puts "\n--- * before + ---"
result = run("2 + 3 * 4")
assert_equal 14, result.raw_value, "2 + 3 * 4 = 14"

puts "\n--- right-associative **: 2 ** 3 ** 2 = 2 ** 9 = 512 ---"
result = run("2 ** 3 ** 2")
assert_equal 512, result.raw_value, "2 ** (3 ** 2) = 512"

puts "\n--- shifts before relational: 1 << 3 > 5 ---"
result = run("1 << 3 > 5")
assert_equal true, result.raw_value, "(1 << 3) > 5 → 8 > 5 = true"

puts "\n--- & before |: 12 & 10 | 3 ---"
result = run("12 & 10 | 3")
assert_equal 11, result.raw_value, "(12 & 10) | 3 = 8 | 3 = 11"

puts "\n--- && before ||: false && true || true ---"
result = run("false && true || true")
assert_equal true, result.raw_value, "(false && true) || true = true"

puts "\n--- parentheses override: (2 + 3) * 4 ---"
result = run("(2 + 3) * 4")
assert_equal 20, result.raw_value, "(2 + 3) * 4 = 20"


puts "\n" + "═" * 65
puts " SECTION 5 — MULTI-STATEMENT BLOCKS"
puts "═" * 65

puts "\n--- count program ---"
result = run("count = 6 << 1; delta = 3; count = count + delta; count")
assert_equal 15, result.raw_value, "count = 12 + 3 = 15"

puts "\n--- chained assignments ---"
result = run("a = 10; b = a * 2; c = b - a; c")
assert_equal 10, result.raw_value, "a=10 b=20 c=10"

puts "\n--- block return is last statement ---"
result = run("1 + 1; 2 + 2; 3 + 3")
assert_equal 6, result.raw_value, "last stmt 3+3=6"


puts "\n" + "═" * 65
puts " SECTION 6 — MEANINGFUL ERROR MESSAGES"
puts "═" * 65
puts ""

assert_raises("undefined variable 'x'") {
  run("x + 1")
}

assert_raises("division by zero") {
  run("10 / 0")
}

assert_raises("type error: float in bitwise context") {
  run("3.5 & 2")
}

assert_raises("type error: string in arithmetic") {
  run('"hello" + 5')
}

assert_raises("type error: non-boolean in &&") {
  run("1 && true")
}

assert_raises("type error: int_to_float applied to float (not int)") {
  run("3.5.to_f")
}

assert_raises("parse error: unexpected token") {
  run("5 + * 3")
}

assert_raises("parse error: missing closing paren") {
  run("(5 + 3")
}

assert_raises("lex error: unknown character @") {
  run("5 @ 3")
}


puts "\n" + "═" * 65
puts " SECTION 7 — LEXER TOKEN STRUCTURE"
puts "═" * 65

puts "\n--- token types and indices for  5 <= 32.0 ---"
tokens = Lexer.new("5 <= 32.0").tokenize
assert_equal :integer_literal, tokens[0].type,        "t[0] type  = :integer_literal"
assert_equal "5",              tokens[0].text,        "t[0] text  = '5'"
assert_equal 0,                tokens[0].start_index, "t[0] start = 0"
assert_equal 0,                tokens[0].end_index,   "t[0] end   = 0"
assert_equal :lte,             tokens[1].type,        "t[1] type  = :lte"
assert_equal "<=",             tokens[1].text,        "t[1] text  = '<='"
assert_equal 2,                tokens[1].start_index, "t[1] start = 2"
assert_equal 3,                tokens[1].end_index,   "t[1] end   = 3"
assert_equal :float_literal,   tokens[2].type,        "t[2] type  = :float_literal"
assert_equal "32.0",           tokens[2].text,        "t[2] text  = '32.0'"
assert_equal 5,                tokens[2].start_index, "t[2] start = 5"
assert_equal 8,                tokens[2].end_index,   "t[2] end   = 8"

puts "\n--- no spaces: 7+2 tokenises correctly ---"
tokens = Lexer.new("7+2").tokenize
assert_equal 3,                tokens.length,   "three tokens"
assert_equal :integer_literal, tokens[0].type,  "7 is integer_literal"
assert_equal :plus,            tokens[1].type,  "+ is plus"
assert_equal :integer_literal, tokens[2].type,  "2 is integer_literal"

puts "\n--- ** is :double_star, not two :star tokens ---"
tokens = Lexer.new("2**9").tokenize
assert_equal :integer_literal, tokens[0].type, "2"
assert_equal :double_star,     tokens[1].type, "**"
assert_equal :integer_literal, tokens[2].type, "9"

puts "\n--- string literal text includes surrounding quotes ---"
tokens = Lexer.new('"hello"').tokenize
assert_equal :string_literal, tokens[0].type, "type = :string_literal"
assert_equal '"hello"',       tokens[0].text, "text = '\"hello\"'"

puts "\n--- keywords recognised ---"
tokens = Lexer.new("true false null print").tokenize
assert_equal :true_literal,  tokens[0].type, "true"
assert_equal :false_literal, tokens[1].type, "false"
assert_equal :null_literal,  tokens[2].type, "null"
assert_equal :print,         tokens[3].type, "print"

puts "\n" + "═" * 65
puts " RESULTS: #{$passed} passed, #{$failed} failed"
puts "═" * 65