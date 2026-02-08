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

# Initialize runtime and visitors
runtime = Runtime.new
eval = Evaluator.new(runtime)
trans = Translator.new

def test_operation(name, node, eval, trans)
  puts "\n=== Testing #{name} ==="
  
  # Translate
  begin
    translation = node.visit(trans)
    puts "Translation: #{translation}"
  rescue => e
    puts "Translation ERROR: #{e.message}"
  end
  
  # Evaluate
  begin
    result = node.visit(eval)
    puts "Evaluation: #{result.raw_value} (type: #{result.class})"
  rescue => e
    puts "Evaluation ERROR: #{e.message}"
  end
end

puts "=" * 60
puts "COMPREHENSIVE AST NODE TESTING"
puts "=" * 60


# 1. PRIMITIVES TEST

puts "\n" + "=" * 60
puts "1. TESTING PRIMITIVES"
puts "=" * 60

test_operation("Integer", Int_Primitive.new(42), eval, trans)
test_operation("Float", Float_Primitive.new(3.14), eval, trans)
test_operation("Boolean true", Boolean_Primitive.new(true), eval, trans)
test_operation("Boolean false", Boolean_Primitive.new(false), eval, trans)
test_operation("String", String_Primitive.new("hello"), eval, trans)
test_operation("Null", Null_Primitive.new, eval, trans)


# 2. ARITHMETIC OPERATIONS TEST

puts "\n" + "=" * 60
puts "2. TESTING ARITHMETIC OPERATIONS"
puts "=" * 60

# Addition
add_node = Add.new(Int_Primitive.new(5), Int_Primitive.new(3))
test_operation("Addition (int + int)", add_node, eval, trans)

add_float_node = Add.new(Float_Primitive.new(2.5), Int_Primitive.new(3))
test_operation("Addition (float + int)", add_float_node, eval, trans)

# Subtraction
sub_node = Subtract.new(Int_Primitive.new(10), Int_Primitive.new(4))
test_operation("Subtraction", sub_node, eval, trans)

# Multiplication
mul_node = Multiply.new(Int_Primitive.new(6), Int_Primitive.new(7))
test_operation("Multiplication", mul_node, eval, trans)

# Division
div_node = Divide.new(Int_Primitive.new(15), Int_Primitive.new(3))
test_operation("Division", div_node, eval, trans)

# Modulo
mod_node = Modulo.new(Int_Primitive.new(17), Int_Primitive.new(5))
test_operation("Modulo", mod_node, eval, trans)

# Exponentiation
exp_node = Exponentiate.new(Int_Primitive.new(2), Int_Primitive.new(8))
test_operation("Exponentiation", exp_node, eval, trans)

# Negation (unary)
neg_node = Negate.new(Int_Primitive.new(7))
test_operation("Negation", neg_node, eval, trans)

# Complex expression: (5 + 3) * (10 - 2)
complex_arith = Multiply.new(
  Add.new(Int_Primitive.new(5), Int_Primitive.new(3)),
  Subtract.new(Int_Primitive.new(10), Int_Primitive.new(2))
)
test_operation("Complex Arithmetic: (5+3)*(10-2)", complex_arith, eval, trans)


# 3. BITWISE OPERATIONS TEST

puts "\n" + "=" * 60
puts "3. TESTING BITWISE OPERATIONS"
puts "=" * 60

# Bitwise AND
b_and_node = BitwiseAnd.new(Int_Primitive.new(5), Int_Primitive.new(3))
test_operation("Bitwise AND (5 & 3)", b_and_node, eval, trans)

# Bitwise OR
b_or_node = BitwiseOr.new(Int_Primitive.new(5), Int_Primitive.new(3))
test_operation("Bitwise OR (5 | 3)", b_or_node, eval, trans)

# Bitwise XOR
b_xor_node = BitwiseXor.new(Int_Primitive.new(5), Int_Primitive.new(3))
test_operation("Bitwise XOR (5 ^ 3)", b_xor_node, eval, trans)

# Bitwise NOT
b_not_node = BitwiseNot.new(Int_Primitive.new(5))
test_operation("Bitwise NOT (~5)", b_not_node, eval, trans)

# Left Shift
lshift_node = LeftShift.new(Int_Primitive.new(1), Int_Primitive.new(3))
test_operation("Left Shift (1 << 3)", lshift_node, eval, trans)

# Right Shift
rshift_node = RightShift.new(Int_Primitive.new(8), Int_Primitive.new(2))
test_operation("Right Shift (8 >> 2)", rshift_node, eval, trans)


# 4. LOGICAL OPERATIONS TEST

puts "\n" + "=" * 60
puts "4. TESTING LOGICAL OPERATIONS"
puts "=" * 60

# Logical AND
and_node = And.new(Boolean_Primitive.new(true), Boolean_Primitive.new(false))
test_operation("Logical AND (true && false)", and_node, eval, trans)

# Logical OR
or_node = Or.new(Boolean_Primitive.new(true), Boolean_Primitive.new(false))
test_operation("Logical OR (true || false)", or_node, eval, trans)

# Logical NOT
not_node = Not.new(Boolean_Primitive.new(true))
test_operation("Logical NOT (!true)", not_node, eval, trans)


# 5. RELATIONAL OPERATIONS TEST

puts "\n" + "=" * 60
puts "5. TESTING RELATIONAL OPERATIONS"
puts "=" * 60

# Equals
eq_node = Equals.new(Int_Primitive.new(5), Int_Primitive.new(5))
test_operation("Equals (5 == 5)", eq_node, eval, trans)

# Not Equals
neq_node = NotEquals.new(Int_Primitive.new(5), Int_Primitive.new(3))
test_operation("Not Equals (5 != 3)", neq_node, eval, trans)

# Less Than
lt_node = LessThan.new(Int_Primitive.new(3), Int_Primitive.new(5))
test_operation("Less Than (3 < 5)", lt_node, eval, trans)

# Less Than or Equal
lte_node = LessThanOrEqual.new(Int_Primitive.new(5), Int_Primitive.new(5))
test_operation("Less Than or Equal (5 <= 5)", lte_node, eval, trans)

# Greater Than
gt_node = GreaterThan.new(Int_Primitive.new(10), Int_Primitive.new(5))
test_operation("Greater Than (10 > 5)", gt_node, eval, trans)

# Greater Than or Equal
gte_node = GreaterThanOrEqual.new(Int_Primitive.new(5), Int_Primitive.new(5))
test_operation("Greater Than or Equal (5 >= 5)", gte_node, eval, trans)


# 6. CASTING OPERATIONS TEST

puts "\n" + "=" * 60
puts "6. TESTING CASTING OPERATIONS"
puts "=" * 60

# Float to Int
f2i_node = FloatToInt.new(Float_Primitive.new(3.99))
test_operation("Float to Int (3.99 -> 3)", f2i_node, eval, trans)

# Int to Float
i2f_node = IntToFloat.new(Int_Primitive.new(42))
test_operation("Int to Float (42 -> 42.0)", i2f_node, eval, trans)


# 7. ERROR HANDLING TEST (Type Mismatches)

puts "\n" + "=" * 60
puts "7. TESTING ERROR HANDLING"
puts "=" * 60

puts "\n--- Testing Invalid Operations ---"

# Adding boolean + number (should error)
begin
  bad_add = Add.new(Boolean_Primitive.new(true), Int_Primitive.new(5))
  result = bad_add.visit(eval)
  puts "UNEXPECTED: Boolean + Int should error but got: #{result}"
rescue => e
  puts "✓ Correctly caught error: #{e.message}"
end

# Bitwise operation with float (should error)
begin
  bad_bitwise = BitwiseAnd.new(Float_Primitive.new(3.14), Int_Primitive.new(5))
  result = bad_bitwise.visit(eval)
  puts "UNEXPECTED: Float & Int should error but got: #{result}"
rescue => e
  puts "✓ Correctly caught error: #{e.message}"
end

# Logical operation with number (should error)
begin
  bad_logic = And.new(Int_Primitive.new(1), Boolean_Primitive.new(true))
  result = bad_logic.visit(eval)
  puts "UNEXPECTED: Int && Boolean should error but got: #{result}"
rescue => e
  puts "✓ Correctly caught error: #{e.message}"
end

# Division by zero (should error)
begin
  bad_div = Divide.new(Int_Primitive.new(5), Int_Primitive.new(0))
  result = bad_div.visit(eval)
  puts "UNEXPECTED: Division by zero should error but got: #{result}"
rescue => e
  puts "✓ Correctly caught error: #{e.message}"
end


# 8. COMPLEX EXPRESSIONS TEST

puts "\n" + "=" * 60
puts "8. TESTING COMPLEX EXPRESSIONS"
puts "=" * 60

# Mixed types: (5 + 3.2) * 2
mixed_node = Multiply.new(
  Add.new(Int_Primitive.new(5), Float_Primitive.new(3.2)),
  Int_Primitive.new(2)
)
test_operation("Mixed types: (5 + 3.2) * 2", mixed_node, eval, trans)

# Combined logical and relational: (5 > 3) && (2 < 4)
combined_node = And.new(
  GreaterThan.new(Int_Primitive.new(5), Int_Primitive.new(3)),
  LessThan.new(Int_Primitive.new(2), Int_Primitive.new(4))
)
test_operation("Combined: (5 > 3) && (2 < 4)", combined_node, eval, trans)

# Nested casting: float -> int -> float
nested_cast = IntToFloat.new(
  FloatToInt.new(
    Float_Primitive.new(7.89)
  )
)
test_operation("Nested casting: 7.89 -> int -> float", nested_cast, eval, trans)


# SUMMARY

puts "\n" + "=" * 60
puts "TESTING COMPLETE!"
puts "=" * 60

# Clear runtime for final test
runtime2 = Runtime.new
eval2 = Evaluator.new(runtime2)
trans2 = Translator.new

# Final comprehensive test with variables
puts "\n=== FINAL COMPREHENSIVE TEST ==="
puts "Testing: x = 10; y = x * 2 + 3; print (y > 20) && (x < 15)"

# Build: x = 10
assign1 = Assignment.new(Int_Primitive.new(10), "x")

# Build: y = x * 2 + 3
assign2 = Assignment.new(
  Add.new(
    Multiply.new(Variable.new("x"), Int_Primitive.new(2)),
    Int_Primitive.new(3)
  ),
  "y"
)

# Build: print (y > 20) && (x < 15)
print_stmt = Print.new(
  And.new(
    GreaterThan.new(Variable.new("y"), Int_Primitive.new(20)),
    LessThan.new(Variable.new("x"), Int_Primitive.new(15))
  )
)

# Block with all statements
final_block = Block.new([assign1, assign2, print_stmt])

puts "\nTranslation:"
puts final_block.visit(trans2)

puts "\nEvaluation:"
result = final_block.visit(eval2)
puts "Final result: #{result.raw_value}"

puts "\n(Note: Variable/Statement tests require partner's code)"