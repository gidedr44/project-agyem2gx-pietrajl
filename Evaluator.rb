require_relative 'Runtime'  
require_relative 'Translator'

require_relative 'Nodes'

class Evaluator

  def initialize(runtime)
    @runtime = runtime
  end

  # Helper functions

  # Handles binary
  def binary_eval(node, op:, type_check:, error_msg:, zero_check: false, make_float: false, result_type:)
    left = node.left.visit(self)
    right = node.right.visit(self)

    # do they need to be a certain type && are they actually?
    unless type_check.call(left, right)
      raise error_msg
    end

    # do we need to check for 0 && is it actually being divided by 0?
    if zero_check && right.raw_value == 0
      raise "division by zero is not allowed"
    end

    l = make_float ? left.raw_value.to_f : left.raw_value # .to_f treats the numbers as floats to do float division
    r = make_float ? right.raw_value.to_f : right.raw_value
    result = l.send(op, r)


    # Should the result be a float or an integer?
    case result_type
    when :numeric
      if make_float || left.is_a?(Float_Primitive) || right.is_a?(Float_Primitive)
        Float_Primitive.new(result.to_f) # does it need to be a float? return a float
      else
        Int_Primitive.new(result) # if not return an int
      end
    when :int
      Int_Primitive.new(result) # return an int if already an int
    when :boolean
      Boolean_Primitive.new(result) # return a bool if already a bool
    else
      raise "Unknown result type"
    end
  end

  # Handles unary
  def unary_eval(node, op, type_check, error_msg, result_class)
    value = node.value.visit(self)

    # do they need to be certain type && are they actually?
    unless type_check.call(value)
      raise error_msg
    end

    result = value.raw_value.send(op)
    result_class.new(result)
  end

  # Arithmetic Operations

  def visit_add(node)
    left = node.left.visit(self)
    right = node.right.visit(self)

    # String concatenation
    if left.is_a?(String_Primitive) && right.is_a?(String_Primitive)
      return String_Primitive.new(left.raw_value + right.raw_value)
    end

    # Otherwise, numeric addition
    binary_eval(
      node,
      op: :+,
      type_check: ->(l,r){ l.numeric? && r.numeric? },
      error_msg: "+ can only work with floats and ints",
      result_type: :numeric # the colon before indicates its a symbol and not a variable, meaning it's immutable
    )
  end

  def visit_divide(node)\
    binary_eval(
      node,
      op: :/,
      type_check: ->(l,r){ l.numeric? && r.numeric? },
      error_msg: "/ can only work with floats and ints",
      zero_check: true,
      make_float: true,
      result_type: :numeric
    )
  end

  def visit_exponentiate(node)
    binary_eval(
      node,
      op: :**,
      type_check: ->(l,r){ l.numeric? && r.numeric? },
      error_msg: "** can only work with floats and ints",
      result_type: :numeric
    )
  end

  def visit_modulo(node)
    binary_eval(
      node,
      op: :%,
      type_check: ->(l,r){ l.numeric? && r.numeric? },
      error_msg: "% can only work with floats and ints",
      result_type: :numeric
    )
  end

  def visit_multiply(node)
    binary_eval(
      node,
      op: :*,
      type_check: ->(l,r){ l.numeric? && r.numeric? },
      error_msg: "* can only work with floats and ints",
      result_type: :numeric
    )
  end

  def visit_negate(node)
    val = node.value.visit(self)

    unless val.numeric?
      raise "negation can only work with numeric values"
    end

    if (val.is_a?(Float_Primitive))
      Float_Primitive.new(-val.raw_value.to_f)
    else
      Int_Primitive.new(-val.raw_value)
    end
  end

  def visit_subtract(node)
    binary_eval(
      node,
      op: :-,
      type_check: ->(l,r){ l.numeric? && r.numeric? },
      error_msg: "- can only work with floats and ints",
      result_type: :numeric
    )
  end

  # Bitwise Operations

  def visit_bitwise_and(node)
    binary_eval(
      node,
      op: :&,
      type_check: ->(l,r){ l.is_a?(Int_Primitive) && r.is_a?(Int_Primitive) },
      error_msg: "& can only work with integers",
      result_type: :int
    )
  end

  def visit_bitwise_not(node)
    unary_eval(
    node,
    :~,
    ->(v){ v.is_a?(Int_Primitive) },
    "Bitwise NOT can only work with integers",
    Int_Primitive
  )
  end

  def visit_bitwise_or(node)
    binary_eval(
      node,
      op: :|,
      type_check: ->(l,r){ l.is_a?(Int_Primitive) && r.is_a?(Int_Primitive) },
      error_msg: "| can only work with integers",
      result_type: :int
    )
  end

  def visit_bitwise_xor(node)
    binary_eval(
      node,
      op: :^,
      type_check: ->(l,r){ l.is_a?(Int_Primitive) && r.is_a?(Int_Primitive) },
      error_msg: "^ can only work with integers",
      result_type: :int
    )
  end

  def visit_left_shift(node)
    binary_eval(
      node,
      op: :<<,
      type_check: ->(l,r){ l.is_a?(Int_Primitive) && r.is_a?(Int_Primitive) },
      error_msg: "<< can only work with integers",
      result_type: :int
    )
  end

  def visit_right_shift(node)
    binary_eval(
      node,
      op: :>>,
      type_check: ->(l,r){ l.is_a?(Int_Primitive) && r.is_a?(Int_Primitive) },
      error_msg: ">> can only work with integers",
      result_type: :int
    )
  end

  # Casting operators

  def visit_float_to_int(node)
    unary_eval(
      node,
      :to_i,
      ->(v){ v.is_a?(Float_Primitive) },
      "float_to_int can only be applied to a float",
      Int_Primitive
    )
  end

  def visit_int_to_float(node)
    unary_eval(
      node,
      :to_f,
      ->(v){ v.is_a?(Int_Primitive) },
      "int_to_float can only be applied to an int",
      Float_Primitive
    )
  end

  # Logical Operations

  def visit_and(node)
    left_val = node.left.visit(self)

    unless left_val.is_a?(Boolean_Primitive)
      raise "&& requires boolean operands"
    end

    # Short-circuit: if left is false, skip evaluating right
    return Boolean_Primitive.new(false) unless left_val.raw_value

    right_val = node.right.visit(self)

    unless right_val.is_a?(Boolean_Primitive)
      raise "&& requires boolean operands"
    end

    Boolean_Primitive.new(right_val.raw_value)
  end

  def visit_not(node)
    unary_eval(
      node,
      :!,
      ->(v){ v.is_a?(Boolean_Primitive) },
      "Logical NOT needs boolean operand",
      Boolean_Primitive
    )
  end

  def visit_or(node)
    left_val = node.left.visit(self)

    unless left_val.is_a?(Boolean_Primitive)
      raise "|| requires boolean operands"
    end

    # Short-circuit: if left is true, skip evaluating right
    return Boolean_Primitive.new(true) if left_val.raw_value

    right_val = node.right.visit(self)

    unless right_val.is_a?(Boolean_Primitive)
      raise "|| requires boolean operands"
    end

    Boolean_Primitive.new(right_val.raw_value)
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
    binary_eval(
      node,
      op: :==,
      type_check: ->(l,r){ true },
      error_msg: "",
      result_type: :boolean
    )
  end

  def visit_greater_than_or_equal(node)
    binary_eval(
      node,
      op: :>=,
      type_check: ->(l,r){ l.numeric? && r.numeric? },
      error_msg: ">= requires numeric operands",
      result_type: :boolean
    )
  end

  def visit_greater_than(node)
    binary_eval(
      node,
      op: :>,
      type_check: ->(l,r){ l.numeric? && r.numeric? },
      error_msg: "> requires numeric operands",
      result_type: :boolean
    )
  end
  
  def visit_less_than_or_equal(node)
    binary_eval(
      node,
      op: :<=,
      type_check: ->(l,r){ l.numeric? && r.numeric? },
      error_msg: "<= requires numeric operands",
      result_type: :boolean
    )
  end

  def visit_less_than(node)
    binary_eval(
      node,
      op: :<,
      type_check: ->(l,r){ l.numeric? && r.numeric? },
      error_msg: "< requires numeric operands",
      result_type: :boolean
    )
  end

  def visit_not_equals(node)
    binary_eval(
      node,
      op: :!=,
      type_check: ->(l,r){ true },
      error_msg: "",
      result_type: :boolean
    )
  end

  # Statements

  def visit_assign(node)
    val = node.assigner.visit(self) # evaluate the right expression

    # determine the variable name (we accept either string or Variable node)
    if node.assignee.is_a?(String)
      var_name = node.assignee
    else
      var_name = node.assignee.name # assume its a Variable node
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
    value = node.statement_to_print.visit(self)
    puts value.raw_value
    # Return a Null_Primitive node
    Null_Primitive.new
  end

  # Variable References

  def visit_variable(node)
    @runtime.get(node.name) # Runtime now handles the undefined variable check
  end

  def visit_if(node)
    # Evaluate the condition
    condition_val = node.condition.visit(self)

    if condition_val.is_a?(Boolean_Primitive) && condition_val.raw_value
      node.then_block.visit(self)   # condition true, evaluate then part
    elsif node.else_block
      node.else_block.visit(self)   # condition false, else provided
    else
      Null_Primitive.new            # condition false, no else, return null
    end
  end

  def visit_while(node)
    result = Null_Primitive.new   # default if loop never runs
    loop do
      condition_val = node.condition.visit(self)
      # Break if condition is not true 
      break unless condition_val.is_a?(Boolean_Primitive) && condition_val.raw_value
      result = node.body.visit(self)
    end
    result    # return value of last iteration
  end

  def visit_for(node)
    # Evaluate start and end expressions, must be numeric
    start_val = node.start_expr.visit(self)
    end_val = node.end_expr.visit(self)
    unless start_val.numeric? && end_val.numeric?
      raise "for loop bounds must be numeric"
    end

    # Convert to integers
    start = start_val.raw_value.to_i
    last  = end_val.raw_value.to_i

    result = Null_Primitive.new
    (start..last).each do |i|
      # Bind the loop variable to the current integer
      @runtime.set(node.var_name, Int_Primitive.new(i))
      result = node.body.visit(self)
    end
    result   # value of the last iteration
  end

  def visit_function_def(node)
    # Do NOT evaluate the body – just store the definition in the runtime.
    @runtime.define_function(node.name, node)
    Null_Primitive.new
  end

  def visit_function_call(node)
    # Look up the function definition from the runtime.
    func = @runtime.get_function(node.name)
    raise "Undefined function '#{node.name}'" unless func

    # Create a new runtime for the function's local scope.
    # This isolates variables inside the function from the outer scope.
    local_runtime = Runtime.new

    # Copy all known function definitions into the local runtime
    @runtime.all_functions.each do |name, definition|
      local_runtime.define_function(name, definition)
    end

    # Bind the parameters: evaluate each argument in the *current* runtime,
    # then assign the resulting value to the parameter name in the local runtime.
    func.param_names.each_with_index do |param, idx|
      arg_val = node.args[idx].visit(self)   # evaluate argument expression
      local_runtime.set(param, arg_val)
    end

    # Create a new evaluator with the local runtime and evaluate the function body.
    evaluator = Evaluator.new(local_runtime)
    begin
      result = func.body.visit(evaluator)
      # If the body finished without a return statement, the result is the last expression's value
      # if functions without explicit return should return null
      result.is_a?(Null_Primitive) ? Null_Primitive.new : result
    rescue ReturnException => e
      # A 'return' statement threw this exception, extract the returned value
      e.value
    end
  end

  def visit_return(node)
    val = node.value.visit(self)
    # Throw the exception to unwind the function call
    # This is to exit the function early
    raise ReturnException.new(val)
  end

end

# This exception is used to the stack when a 'return' statement is executed
# A controlled jump out of the function, put outside eval class because ruby allows it lol
class ReturnException < StandardError
  attr_reader :value
  def initialize(value)
    @value = value
    super("return")   # message not used, but required for StandardError
  end
end