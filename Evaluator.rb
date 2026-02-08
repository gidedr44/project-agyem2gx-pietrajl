require_relative 'Runtime'  
require_relative 'Translator'

require_relative 'arithmetic operations/Addition'
require_relative 'arithmetic operations/Division'
require_relative 'arithmetic operations/Exponentiation'
require_relative 'arithmetic operations/Modulo'
require_relative 'arithmetic operations/Multiplication'
require_relative 'arithmetic operations/Negation'
require_relative 'arithmetic operations/Subtraction'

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
require_relative 'relational operations/Greater_Than_Or_Equal_To'
require_relative 'relational operations/Greater_Than'
require_relative 'relational operations/Less_Than_Or_Equal_To'
require_relative 'relational operations/Less_Than'
require_relative 'relational operations/Not_Equals'

require_relative 'statements/Assignment'
require_relative 'statements/Block'
require_relative 'statements/Print'

require_relative 'variable references/Variable'

class Evaluator

  def initialize(runtime)
    @runtime = runtime
  end
  # Arithmetic Operations

  def visit_add(node)
    left_val = node.left.visit(self) # get the left subtree, visit it, run eval
    right_val = node.right.visit(self) # get the right subtree, visit it, run eval

    # are they numeric values
    unless left_val.numeric? && right_val.numeric?
      raise "+ can only work with fractions, floats, and ints"
    end

    # only accepting integers and floats
    if left_val.is_a?(Float_Primitive) || right_val.is_a?(Float_Primitive) # if either value is a float
      Float_Primitive.new(left_val.raw_value.to_f + right_val.raw_value.to_f) # return a float
    else
      Int_Primitive.new(left_val.raw_value + right_val.raw_value) # otherwise return an int
    end
  end

  def visit_divide(node)
    left_val = node.left.visit(self) # get the left subtree, visit it, run eval
    right_val = node.right.visit(self) # get the right subtree, visit it, run eval

    # are they numeric values
    unless left_val.numeric? && right_val.numeric?
      raise "/ can only work with fractions, floats, and ints"
    end

    if right_val.raw_value == 0
      raise "division by zero is not allowed"
    end

    # divide always returns a float
    Float_Primitive.new(left_val.raw_value.to_f / right_val.raw_value.to_f) # .to_f treats the numbers as floats to do float division
  end

  def visit_exponentiate(node)
    left_val = node.left.visit(self) # get the left subtree, visit it, run eval
    right_val = node.right.visit(self) # get the right subtree, visit it, run eval

    # are they numeric values
    unless left_val.numeric? && right_val.numeric?
      raise "** can only work with fractions, floats, and ints"
    end
    
    # only accepting integers and floats
    if left_val.is_a?(Float_Primitive) || right_val.is_a?(Float_Primitive) # if either value is a float
      Float_Primitive.new(left_val.raw_value.to_f ** right_val.raw_value.to_f) # return a float
    else
      Int_Primitive.new(left_val.raw_value ** right_val.raw_value) # otherwise return an int
    end
  end

  def visit_modulo(node)
    left_val = node.left.visit(self) # get the left subtree, visit it, run eval
    right_val = node.right.visit(self) # get the right subtree, visit it, run eval

    # are they numeric values
    unless left_val.numeric? && right_val.numeric?
      raise "% can only work with fractions, floats, and ints"
    end

    if right_val.raw_value == 0
      raise "modulo by zero is not allowed"
    end

    # only accepting integers and floats
    if left_val.is_a?(Float_Primitive) || right_val.is_a?(Float_Primitive) # if either value is a float
      Float_Primitive.new(left_val.raw_value.to_f % right_val.raw_value.to_f) # return a float
    else
      Int_Primitive.new(left_val.raw_value % right_val.raw_value) # otherwise return an int
    end
  end

  def visit_multiply(node)
    left_val = node.left.visit(self) # get the left subtree, visit it, run eval
    right_val = node.right.visit(self) # get the right subtree, visit it, run eval

    # are they numeric values
    unless left_val.numeric? && right_val.numeric?
      raise "* can only work with fractions, floats, and ints"
    end

    # only accepting integers and floats
    if left_val.is_a?(Float_Primitive) || right_val.is_a?(Float_Primitive) # if either value is a float
      Float_Primitive.new(left_val.raw_value.to_f * right_val.raw_value.to_f) # return a float
    else
      Int_Primitive.new(left_val.raw_value * right_val.raw_value) # otherwise return an int
    end
  end

  def visit_negate(node)
    val = node.value.visit(self)

    # are they numeric values
    unless val.numeric?
      raise "negation can only be done with numeric values"
    end

    # only accepting integers and floats
    if val.is_a?(Float_Primitive)
      Float_Primitive.new(-val.raw_value) # return a float
    else
      Int_Primitive.new(-val.raw_value) # otherwise return an int
    end
  end

  def visit_subtract(node)
    left_val = node.left.visit(self) # get the left subtree, visit it, run eval
    right_val = node.right.visit(self) # get the right subtree, visit it, run eval

    # are they numeric values
    unless left_val.numeric? && right_val.numeric?
      raise "- can only work with fractions, floats, and ints"
    end

    # only accepting integers and floats
    if left_val.is_a?(Float_Primitive) || right_val.is_a?(Float_Primitive) # if either value is a float
      Float_Primitive.new(left_val.raw_value.to_f - right_val.raw_value.to_f) # return a float
    else
      Int_Primitive.new(left_val.raw_value - right_val.raw_value) # otherwise return an int
    end
  end

  # Bitwise Operations

  def visit_bitwise_and(node)
    left_val = node.left.visit(self) # get the left subtree, visit it, run eval
    right_val = node.right.visit(self) # get the right subtree, visit it, run eval

    # are they integers? can only be done with ints
    unless left_val.is_a?(Int_Primitive) && right_val.is_a?(Int_Primitive)
      raise "& can only be done with integers"
    end

    Int_Primitive.new(left_val.raw_value & right_val.raw_value)
  end

  def visit_bitwise_not(node)
    val = node.value.visit(self)

    # are they integers? can only be done with ints
    unless val.is_a?(Int_Primitive)
      raise "~ can only be done with integers"
    end

    Int_Primitive.new(~val.raw_value)
  end

  def visit_bitwise_or(node)
    left_val = node.left.visit(self) # get the left subtree, visit it, run eval
    right_val = node.right.visit(self) # get the right subtree, visit it, run eval

    # are they integers? can only be done with ints
    unless left_val.is_a?(Int_Primitive) && right_val.is_a?(Int_Primitive)
      raise "| can only be done with integers"
    end

    Int_Primitive.new(left_val.raw_value | right_val.raw_value)
  end

  def visit_bitwise_xor(node)
    left_val = node.left.visit(self) # get the left subtree, visit it, run eval
    right_val = node.right.visit(self) # get the right subtree, visit it, run eval

    # are they integers? can only be done with ints
    unless left_val.is_a?(Int_Primitive) && right_val.is_a?(Int_Primitive)
      raise "^ can only be done with integers"
    end

    Int_Primitive.new(left_val.raw_value ^ right_val.raw_value)
  end

  def visit_left_shift(node)
    left_val = node.left.visit(self) # get the left subtree, visit it, run eval
    right_val = node.right.visit(self) # get the right subtree, visit it, run eval

    # are they integers? can only be done with ints
    unless left_val.is_a?(Int_Primitive) && right_val.is_a?(Int_Primitive)
      raise "<< can only be done with integers"
    end

    Int_Primitive.new(left_val.raw_value << right_val.raw_value)
  end

  def visit_right_shift(node)
    left_val = node.left.visit(self) # get the left subtree, visit it, run eval
    right_val = node.right.visit(self) # get the right subtree, visit it, run eval

    # are they integers? can only be done with ints
    unless left_val.is_a?(Int_Primitive) && right_val.is_a?(Int_Primitive)
      raise ">> can only be done with integers"
    end

    Int_Primitive.new(left_val.raw_value >> right_val.raw_value)
  end

  # Casting Operators

  def visit_float_to_int(node)
    val = node.operand.visit(self)

    # boolean?
    unless val.is_a?(Float_Primitive)
      raise "float_to_int can only be applied to a float"
    end

    Int_Primitive.new(val.raw_value.to_i)
  end

  def visit_int_to_float(node)
    val = node.operand.visit(self)

    # boolean?
    unless val.is_a?(Int_Primitive)
      raise "int_to_float can only be applied to an int"
    end

    Float_Primitive.new(val.raw_value.to_f)
  end

  # Logical Operations

  def visit_and(node)
    left_val = node.left.visit(self) # get the left subtree, visit it, run eval
    right_val = node.right.visit(self) # get the right subtree, visit it, run eval

    # are they boolean operands?
    unless left_val.is_a?(Boolean_Primitive) && right_val.is_a?(Boolean_Primitive)
      raise "&& needs boolean operands"
    end

    Boolean_Primitive.new(left_val.raw_value && right_val.raw_value)
  end

  def visit_not(node)
    val = node.value.visit(self)

    # boolean?
    unless val.is_a?(Boolean_Primitive)
      raise "Logical NOT needs boolean operand"
    end

    Boolean_Primitive.new(!val.raw_value)
  end

  def visit_or(node)
    left_val = node.left.visit(self) # get the left subtree, visit it, run eval
    right_val = node.right.visit(self) # get the right subtree, visit it, run eval

    # are they boolean operands?
    unless left_val.is_a?(Boolean_Primitive) && right_val.is_a?(Boolean_Primitive)
      raise "|| needs boolean operands"
    end

    Boolean_Primitive.new(left_val.raw_value || right_val.raw_value)
  end

  # Primitives

  def visit_boolean(node)
    node
  end

  def visit_float(node)
    node
  end

  def visit_int(node)
    node
  end

  def visit_null(node)
    node
  end

  def visit_string(node)
    node
  end

  # Relational Operations

  def visit_equals(node)
    left_val = node.left.visit(self) # get the left subtree, visit it, run eval
    right_val = node.right.visit(self) # get the right subtree, visit it, run eval

    Boolean_Primitive.new(left_val.raw_value == right_val.raw_value)
  end

  def visit_greater_than_or_equal(node)
    left_val = node.left.visit(self) # get the left subtree, visit it, run eval
    right_val = node.right.visit(self) # get the right subtree, visit it, run eval

    unless left_val.numeric? && right_val.numeric?
      raise ">= can only work with numeric values"
    end

    Boolean_Primitive.new(left_val.raw_value >= right_val.raw_value)
  end

  def visit_greater_than(node)
    left_val = node.left.visit(self) # get the left subtree, visit it, run eval
    right_val = node.right.visit(self) # get the right subtree, visit it, run eval

    unless left_val.numeric? && right_val.numeric?
      raise "> can only work with numeric values"
    end

    Boolean_Primitive.new(left_val.raw_value > right_val.raw_value)
  end
  
  def visit_less_than_or_equal(node)
    left_val = node.left.visit(self) # get the left subtree, visit it, run eval
    right_val = node.right.visit(self) # get the right subtree, visit it, run eval

    unless left_val.numeric? && right_val.numeric?
      raise "<= can only work with numeric values"
    end

    Boolean_Primitive.new(left_val.raw_value <= right_val.raw_value)
  end

  def visit_less_than(node)
    left_val = node.left.visit(self) # get the left subtree, visit it, run eval
    right_val = node.right.visit(self) # get the right subtree, visit it, run eval

    unless left_val.numeric? && right_val.numeric?
      raise "< can only work with numeric values"
    end

    Boolean_Primitive.new(left_val.raw_value < right_val.raw_value)
  end

  def visit_not_equals(node)
    left_val = node.left.visit(self) # get the left subtree, visit it, run eval
    right_val = node.right.visit(self) # get the right subtree, visit it, run eval

    Boolean_Primitive.new(left_val.raw_value != right_val.raw_value)
  end

  # Statements

  def visit_assign(node)
    val = node.assigner.visit(self) # evaluate the right expression

    # determine the variable name (we accept either string or Variable node)
    if node.assignee.is_a?(Variable)
      var_name = node.assignee.name
    else
      var_name = node.assignee # assume its a string
    end

    @runtime.set(var_name, val) # store it in the runtime
    val # return the assigned value
  end

  def visit_block(node)
    result = nil
    node.sequence.each do |stmt| # iterate over the array of statements
      result = stmt.visit(self) # evaluate each one in order
    end
    result # return value of the last statement
  end

  def visit_print(node)
    val = node.statement_to_print.visit(self)
    puts val.raw_value # print raw value of the primitive
    val # then return it
  end

  # Variable References

  def visit_variable(node)
    val = @runtime.get(node.name) # lookup variable in runtime
    if val.nil?
      raise "Undefined variable #{node.name}" # if it doesn't exist
    end
    val # return if it does
  end

end