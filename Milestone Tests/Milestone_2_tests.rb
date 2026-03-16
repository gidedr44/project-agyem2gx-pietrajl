# Milestone_2_tests.rb

require_relative '../Runtime'
require_relative '../Evaluator'
require_relative '../Nodes'
require_relative '../Token'
require_relative '../Lexer'
require_relative '../Parser'

# test harness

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

# Lex + parse + evaluate a complete source program through the interpreter.
# Returns the primitive value of the last executed statement.
def run(source)
  runtime = Runtime.new
  tokens  = Lexer.new(source).lex
  ast     = Parser.new(tokens).parse
  ast.visit(Evaluator.new(runtime))
end

# ═══════════════════════════════════════════════════════════════════════════
puts "\n" + "═" * 65
puts " SECTION 1 — ARITHMETIC PROGRAMS"
puts "═" * 65

# --- print 5 + 2 ---
puts "\n[print 5 + 2]"
run("print 5 + 2")
assert_equal 7, run("5 + 2").raw_value, "5 + 2 = 7"

# --- print 10 * 6 - 10 % 4 ---
puts "\n[print 10 * 6 - 10 % 4]"
run("print 10 * 6 - 10 % 4")
assert_equal 58, run("10 * 6 - 10 % 4").raw_value, "10 * 6 - 10 % 4 = 58"

# --- print (5 + 2) * 3 % 4 ---
puts "\n[print (5 + 2) * 3 % 4]"
run("print (5 + 2) * 3 % 4")
assert_equal 1, run("(5 + 2) * 3 % 4").raw_value, "(5 + 2) * 3 % 4 = 1"

# --- print ~6 ---
puts "\n[print ~6]"
run("print ~6")
assert_equal(-7, run("~6").raw_value, "~6 = -7")

# --- print 2 ** 9 ---
puts "\n[print 2 ** 9]"
run("print 2 ** 9")
assert_equal 512, run("2 ** 9").raw_value, "2 ** 9 = 512"

# --- print 45 & ---(1 + 3) ---
puts "\n[print 45 & ---(1 + 3)]"
run("print 45 & ---(1 + 3)")
assert_equal 44, run("45 & ---(1 + 3)").raw_value, "45 & ---(1 + 3) = 44"

# --- block ending with 9 << 1: final value must be value of last statement ---
puts "\n[print 5 + 2; print 2 ** 9; 9 << 1]"
result = run("print 5 + 2; print 2 ** 9; 9 << 1")
assert_equal 18, result.raw_value, "block final value = last statement: 9 << 1 = 18"

# ═══════════════════════════════════════════════════════════════════════════
puts "\n" + "═" * 65
puts " SECTION 2 — LOGIC PROGRAMS"
puts "═" * 65

puts "\n[print 8 >= 7 + 1]"
run("print 8 >= 7 + 1")
assert_equal true, run("8 >= 7 + 1").raw_value, "8 >= 7 + 1 = true"

puts "\n[print !!!!false]"
run("print !!!!false")
assert_equal false, run("!!!!false").raw_value, "!!!!false = false"

puts "\n[print true || !false]"
run("print true || !false")
assert_equal true, run("true || !false").raw_value, "true || !false = true"

puts "\n[print (5 > 3) && !(2 > 8)]"
run("print (5 > 3) && !(2 > 8)")
assert_equal true, run("(5 > 3) && !(2 > 8)").raw_value, "(5 > 3) && !(2 > 8) = true"

# ═══════════════════════════════════════════════════════════════════════════
puts "\n" + "═" * 65
puts " SECTION 3 — VARIABLES PROGRAM (run entirely through interpreter)"
puts "═" * 65

# Required program run as a single source string:
#   x = 5
#   print x + x * x
#   x = 999
#   print x
puts "\n[x = 5; print x + x * x; x = 999; print x]"
source = "x = 5; print x + x * x; x = 999; print x"
result = run(source)
# last statement is `print x` which prints 999 and returns Null
assert_equal nil, result.raw_value, "last statement is print, returns nil"

# Verify intermediate values by ending the block at each point
assert_equal 30,  run("x = 5; x + x * x").raw_value,  "x=5: x + x*x = 30"
assert_equal 999, run("x = 5; x = 999; x").raw_value,  "x reassigned to 999"

# ═══════════════════════════════════════════════════════════════════════════
puts "\n" + "═" * 65
puts " SECTION 4 — MULTI-STATEMENT PROGRAMS (required by spec)"
puts "═" * 65

# Program 1: count = 6 << 1; delta = 3; count = count + delta; print count
puts "\n[count = 6 << 1; delta = 3; count = count + delta; print count]"
source1 = "count = 6 << 1; delta = 3; count = count + delta; print count"
run(source1)
assert_equal 15, run("count = 6 << 1; delta = 3; count = count + delta; count").raw_value,
  "count = 12 + 3 = 15"

# Program 2: n = 18; print n <= 18; print 13 <= n && n <= 16; print -(n ** 2)
puts "\n[n = 18; print n <= 18; print 13 <= n && n <= 16; print -(n ** 2)]"
source2 = "n = 18; print n <= 18; print 13 <= n && n <= 16; print -(n ** 2)"
run(source2)
assert_equal true,  run("n = 18; n <= 18").raw_value,              "n=18: n <= 18 = true"
assert_equal false, run("n = 18; 13 <= n && n <= 16").raw_value,   "n=18: 13<=n && n<=16 = false"
assert_equal(-324,  run("n = 18; -(n ** 2)").raw_value,            "n=18: -(n**2) = -324")

# Program 3: x = 17; print x
puts "\n[x = 17; print x]"
source3 = "x = 17; print x"
run(source3)
assert_equal 17, run("x = 17; x").raw_value, "x = 17"

# ═══════════════════════════════════════════════════════════════════════════
puts "\n" + "═" * 65
puts " SECTION 5 — MIXED PRECEDENCE"
puts "═" * 65

assert_equal 14,   run("2 + 3 * 4").raw_value,         "* before +: 2 + 3*4 = 14"
assert_equal 512,  run("2 ** 3 ** 2").raw_value,        "right-assoc **: 2**(3**2) = 512"
assert_equal true, run("1 << 3 > 5").raw_value,         "(1<<3) > 5 = true"
assert_equal 11,   run("12 & 10 | 3").raw_value,        "(12&10) | 3 = 11"
assert_equal true, run("false && true || true").raw_value, "(false&&true)||true = true"
assert_equal 20,   run("(2 + 3) * 4").raw_value,        "parens override: (2+3)*4 = 20"
assert_equal 3.5,  run("7.to_f / 2").raw_value,         "cast then divide: 7.to_f/2 = 3.5"
assert_equal 9,    run("9.9.to_i").raw_value,            "float to int truncates: 9.9.to_i = 9"

# ═══════════════════════════════════════════════════════════════════════════
puts "\n" + "═" * 65
puts " SECTION 6 — MEANINGFUL ERROR MESSAGES"
puts "═" * 65
puts ""

assert_raises("undefined variable") {
  run("x + 1")
}

assert_raises("division by zero") {
  run("10 / 0")
}

assert_raises("type error: float in bitwise op") {
  run("3.5 & 2")
}

assert_raises("type error: string in arithmetic") {
  run('"hello" + 5')
}

assert_raises("type error: non-boolean in &&") {
  run("1 && true")
}

assert_raises("type error: wrong cast direction") {
  run("3.5.to_f")
}

assert_raises("parse error: unexpected token") {
  run("5 + * 3")
}

assert_raises("parse error: missing closing paren") {
  run("(5 + 3")
}

assert_raises("lex error: unknown character") {
  run("5 @ 3")
}

# ═══════════════════════════════════════════════════════════════════════════
puts "\n" + "═" * 65
puts " SECTION 7 — LEXER TOKEN STRUCTURE"
puts "═" * 65

puts "\n--- 5 <= 32.0 ---"
tokens = Lexer.new("5 <= 32.0").lex
assert_equal :integer_literal, tokens[0].type,        "t[0] :integer_literal"
assert_equal "5",              tokens[0].text,        "t[0] text = '5'"
assert_equal 0,                tokens[0].start_index, "t[0] start = 0"
assert_equal 0,                tokens[0].end_index,   "t[0] end = 0"
assert_equal :lte,             tokens[1].type,        "t[1] :lte"
assert_equal "<=",             tokens[1].text,        "t[1] text = '<='"
assert_equal 2,                tokens[1].start_index, "t[1] start = 2"
assert_equal 3,                tokens[1].end_index,   "t[1] end = 3"
assert_equal :float_literal,   tokens[2].type,        "t[2] :float_literal"
assert_equal "32.0",           tokens[2].text,        "t[2] text = '32.0'"
assert_equal 5,                tokens[2].start_index, "t[2] start = 5"
assert_equal 8,                tokens[2].end_index,   "t[2] end = 8"

puts "\n--- no spaces: 7+2 ---"
tokens = Lexer.new("7+2").lex
assert_equal 3,                tokens.length,   "three tokens"
assert_equal :integer_literal, tokens[0].type,  "7"
assert_equal :plus,            tokens[1].type,  "+"
assert_equal :integer_literal, tokens[2].type,  "2"

puts "\n--- 2**9 produces :double_star, not two :star ---"
tokens = Lexer.new("2**9").lex
assert_equal :double_star, tokens[1].type, "** is :double_star"

puts "\n--- keywords ---"
tokens = Lexer.new("true false null print").lex
assert_equal :true_literal,  tokens[0].type, "true"
assert_equal :false_literal, tokens[1].type, "false"
assert_equal :null_literal,  tokens[2].type, "null"
assert_equal :print,         tokens[3].type, "print"
