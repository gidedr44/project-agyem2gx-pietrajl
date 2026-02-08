require_relative 'Runtime'
require_relative 'Translator'
require_relative 'Evaluator'

require_relative 'arithmetic operations/Addition'
require_relative 'arithmetic operations/Subtraction'
require_relative 'arithmetic operations/Multiplication'
require_relative 'arithmetic operations/Division'
require_relative 'arithmetic operations/Exponentiation'
require_relative 'arithmetic operations/Modulo'
require_relative 'arithmetic operations/Negation'

require_relative 'primitives/Int_Primitive'
require_relative 'primitives/Float_Primitive'
require_relative 'primitives/Boolean_Primitive'
require_relative 'primitives/Null_Primitive'
require_relative 'primitives/String_Primitive'

require_relative 'bitwise operations/Bitwise_AND'
require_relative 'bitwise operations/Bitwise_NOT'
require_relative 'bitwise operations/Bitwise_OR'
require_relative 'bitwise operations/Bitwise_XOR'
require_relative 'bitwise operations/Left_Shift'
require_relative 'bitwise operations/Right_Shift'

require_relative 'casting operators/Float_To_Int'
require_relative 'casting operators/Int_To_Float'

require_relative 'logical operations/Logical_AND'
require_relative 'logical operations/Logical_NOT'
require_relative 'logical operations/Logical_OR'

require_relative 'relational operations/Equals'
require_relative 'relational operations/Not_Equals'
require_relative 'relational operations/Less_Than'
require_relative 'relational operations/Less_Than_Or_Equal_To'
require_relative 'relational operations/Greater_Than'
require_relative 'relational operations/Greater_Than_Or_Equal_To'

require_relative 'statements/Assignment'
require_relative 'statements/Block'
require_relative 'statements/Print'

require_relative 'variable references/Variable'

def test_and_print(name, ast, eval, trans)
  puts "\n" + "=" * 60
  puts "#{name}"
  puts "=" * 60
  
  puts "\nTranslation:"
  begin
    translation = ast.visit(trans)
    puts "  #{translation}"
  rescue => e
    puts "  ERROR in translation: #{e.message}"
  end
  
  puts "\nEvaluation:"
  begin
    result = ast.visit(eval)
    puts "  Result: #{result.raw_value}"
    puts "  Type: #{result.class}"
  rescue => e
    puts "  ERROR in evaluation: #{e.message}"
  end
end

# Initialize
runtime = Runtime.new
eval = Evaluator.new(runtime)
trans = Translator.new

# ============================================
# PART 1: SINGLE EXPRESSIONS
# ============================================

puts "\nPART 1: SINGLE EXPRESSIONS"
puts "=" * 60

# 1. Arithmetic: (7 * 4 + 3) % 12
ast1 = Modulo.new(
  Add.new(
    Multiply.new(Int_Primitive.new(7), Int_Primitive.new(4)),
    Int_Primitive.new(3)
  ),
  Int_Primitive.new(12)
)
test_and_print("AST: (7 * 4 + 3) % 12", ast1, eval, trans)

# 2. Arithmetic negation and rvalues: a * b
ast2 = Multiply.new(
  Variable.new("a"),
  Variable.new("b")
)
test_and_print("AST: a * b (with runtime values)", ast2, eval, trans)

# First set runtime values for a and b
runtime.set("a", Int_Primitive.new(5))
runtime.set("b", Int_Primitive.new(3))
ast2_with_vals = Multiply.new(
  Variable.new("a"),
  Variable.new("b")
)
test_and_print("AST: a * b (a=5, b=3 in runtime)", ast2_with_vals, eval, trans)

# 3. Rvalue lookup and shift: i << 3
runtime.set("i", Int_Primitive.new(4))
ast3 = LeftShift.new(
  Variable.new("i"),
  Int_Primitive.new(3)
)
test_and_print("AST: i << 3 (i=4 in runtime)", ast3, eval, trans)

# 4. Rvalue lookup and comparison: j == j + 0
runtime.set("j", Int_Primitive.new(7))
ast4 = Equals.new(
  Variable.new("j"),
  Add.new(Variable.new("j"), Int_Primitive.new(0))
)
test_and_print("AST: j == j + 0 (j=7 in runtime)", ast4, eval, trans)

# 5. Logic and comparison: !(3.3 > 3.2)
ast5 = Not.new(
  GreaterThan.new(
    Float_Primitive.new(3.3),
    Float_Primitive.new(3.2)
  )
)
test_and_print("AST: !(3.3 > 3.2)", ast5, eval, trans)

# 6. Double negation: --(6 * 8)
ast6 = Negate.new(
  Negate.new(
    Multiply.new(Int_Primitive.new(6), Int_Primitive.new(8))
  )
)
test_and_print("AST: --(6 * 8)", ast6, eval, trans)

# 7. Bitwise operations: ~5 | ~8
ast7 = BitwiseOr.new(
  BitwiseNot.new(Int_Primitive.new(5)),
  BitwiseNot.new(Int_Primitive.new(8))
)
test_and_print("AST: ~5 | ~8", ast7, eval, trans)

# 8. Casting: float(7) / 2
ast8 = Divide.new(
  IntToFloat.new(Int_Primitive.new(7)),
  Int_Primitive.new(2)
)
test_and_print("AST: float(7) / 2", ast8, eval, trans)

# 9. Assignment: n = 9 & 3
ast9 = Assignment.new(
  BitwiseAnd.new(Int_Primitive.new(9), Int_Primitive.new(3)),
  "n"
)
test_and_print("AST: n = 9 & 3", ast9, eval, trans)

# ============================================
# PART 2: TYPE ERROR EXAMPLES
# ============================================

puts "\n\nPART 2: TYPE ERROR EXAMPLES (SHOULD FAIL)"
puts "=" * 60

# 1. 7.5 << 2 (float left shift)
type_error1 = LeftShift.new(
  Float_Primitive.new(7.5),
  Int_Primitive.new(2)
)
test_and_print("TYPE ERROR: 7.5 << 2", type_error1, eval, trans)

# 2. true >= 10 (boolean comparison)
type_error2 = GreaterThanOrEqual.new(
  Boolean_Primitive.new(true),
  Int_Primitive.new(10)
)
test_and_print("TYPE ERROR: true >= 10", type_error2, eval, trans)

# 3. "fooo" / 3 (string division)
type_error3 = Divide.new(
  String_Primitive.new("fooo"),
  Int_Primitive.new(3)
)
test_and_print("TYPE ERROR: \"fooo\" / 3", type_error3, eval, trans)

# Additional type errors of our own
puts "\nAdditional Type Errors:"

# 4. Boolean bitwise operation
type_error4 = BitwiseAnd.new(
  Boolean_Primitive.new(true),
  Int_Primitive.new(5)
)
test_and_print("TYPE ERROR: true & 5", type_error4, eval, trans)

# 5. String addition with number
type_error5 = Add.new(
  String_Primitive.new("hello"),
  Int_Primitive.new(5)
)
test_and_print("TYPE ERROR: \"hello\" + 5", type_error5, eval, trans)

# 6. Logical operation with numbers
type_error6 = And.new(
  Int_Primitive.new(1),
  Int_Primitive.new(0)
)
test_and_print("TYPE ERROR: 1 && 0", type_error6, eval, trans)

# ============================================
# PART 3: MULTI-STATEMENT PROGRAMS
# ============================================

puts "\n\nPART 3: MULTI-STATEMENT PROGRAMS"
puts "=" * 60

# Program 1: x = 17; print x
puts "\nProgram 1: x = 17; print x"
program1 = Block.new([
  Assignment.new(Int_Primitive.new(17), "x"),
  Print.new(Variable.new("x"))
])

runtime1 = Runtime.new
eval1 = Evaluator.new(runtime1)
trans1 = Translator.new

puts "Translation:"
puts program1.visit(trans1)
puts "\nEvaluation Output:"
result1 = program1.visit(eval1)
puts "Program returns: #{result1.raw_value}"

# Program 2: count = 6 << 1; delta = 3; count = count + delta; print count
puts "\n\nProgram 2: count = 6 << 1; delta = 3; count = count + delta; print count"
program2 = Block.new([
  Assignment.new(
    LeftShift.new(Int_Primitive.new(6), Int_Primitive.new(1)),
    "count"
  ),
  Assignment.new(Int_Primitive.new(3), "delta"),
  Assignment.new(
    Add.new(Variable.new("count"), Variable.new("delta")),
    "count"
  ),
  Print.new(Variable.new("count"))
])

runtime2 = Runtime.new
eval2 = Evaluator.new(runtime2)
trans2 = Translator.new

puts "Translation:"
puts program2.visit(trans2)
puts "\nEvaluation Output:"
result2 = program2.visit(eval2)
puts "Program returns: #{result2.raw_value}"

# Program 3: 
# n = 18
# print n <= 18
# print 13 <= n && n <= 16
# print -(n ** 2)
puts "\n\nProgram 3: n = 18; print n <= 18; print 13 <= n && n <= 16; print -(n ** 2)"
program3 = Block.new([
  Assignment.new(Int_Primitive.new(18), "n"),
  Print.new(
    LessThanOrEqual.new(Variable.new("n"), Int_Primitive.new(18))
  ),
  Print.new(
    And.new(
      LessThanOrEqual.new(Int_Primitive.new(13), Variable.new("n")),
      LessThanOrEqual.new(Variable.new("n"), Int_Primitive.new(16))
    )
  ),
  Print.new(
    Negate.new(
      Exponentiate.new(Variable.new("n"), Int_Primitive.new(2))
    )
  )
])

runtime3 = Runtime.new
eval3 = Evaluator.new(runtime3)
trans3 = Translator.new

puts "Translation:"
puts program3.visit(trans3)
puts "\nEvaluation Output:"
result3 = program3.visit(eval3)
puts "Program returns: #{result3.raw_value}"