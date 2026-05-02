# Represents an if, then, else construct
# Stores the condition expression, the then block, and else block
# When evaluated, the condition decides which block runs
class If
  attr_reader :condition, :then_block, :else_block, :start_index, :end_index
  def initialize(condition, then_block, else_block = nil, start_index = nil, end_index = nil)
    @condition = condition    # expression node 
    @then_block = then_block  # Block node for the 'then' part
    @else_block = else_block  # Block node for the 'else' part, can also be nil
    @start_index = start_index
    @end_index = end_index
  end
  def visit(visitor)
    visitor.visit_if(self)    # goes to evaluator/translator
  end
end

# Represents a while loop, repeats the block as long as condition is true
# Returns the value of the last evaluated statement in the body
class While
  attr_reader :condition, :body, :start_index, :end_index
  def initialize(condition, body, start_index = nil, end_index = nil)
    @condition = condition    # expression that must be boolean
    @body = body              # Block node executed repeatedly
    @start_index = start_index
    @end_index = end_index
  end
  def visit(visitor)
    visitor.visit_while(self)
  end
end

# Represents a for-in-range loop, example for i in 1..10 do ... end
# The loop variable is set to each integer from start to end inclusive
# Returns the value of the last iteration's body, or null if the range is empty
class For
  attr_reader :var_name, :start_expr, :end_expr, :body, :start_index, :end_index
  def initialize(var_name, start_expr, end_expr, body, start_index = nil, end_index = nil)
    @var_name = var_name      # variable name (string) to bind each iteration
    @start_expr = start_expr  # expression for start of range
    @end_expr = end_expr      # expression for end of range
    @body = body              # Block node executed each iteration
    @start_index = start_index
    @end_index = end_index
  end
  def visit(visitor)
    visitor.visit_for(self)
  end
end

# Stores a user defined function, the body is not evaluated when the definition is encountered
# Instead, the function node is stored in the runtime's function table
class FunctionDef
  attr_reader :name, :param_names, :body, :start_index, :end_index
  def initialize(name, param_names, body, start_index = nil, end_index = nil)
    @name = name                # function name 
    @param_names = param_names  # array of parameter names 
    @body = body                # Block node representing the function's body
    @start_index = start_index
    @end_index = end_index
  end
  def visit(visitor)
    visitor.visit_function_def(self)
  end
end

# Represents a call to a previously defined function
# Stores the function name and the list of argument expressions
class FunctionCall
  attr_reader :name, :args, :start_index, :end_index
  def initialize(name, args, start_index = nil, end_index = nil)
    @name = name          # function name 
    @args = args          # array of expression nodes for arguments
    @start_index = start_index
    @end_index = end_index
  end
  def visit(visitor)
    visitor.visit_function_call(self)
  end
end

# Represents a 'return' statement inside a function
# The return value is stored and then thrown up the call stack using an exception
# This unwinds the function body and stops further execution
class Return
  attr_reader :value, :start_index, :end_index
  def initialize(value, start_index = nil, end_index = nil)
    @value = value        # expression whose value is returned
    @start_index = start_index
    @end_index = end_index
  end
  def visit(visitor)
    visitor.visit_return(self)
  end
end