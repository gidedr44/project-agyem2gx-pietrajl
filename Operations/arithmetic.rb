require_relative '../nodes/BinaryNode'
require_relative '../nodes/UnaryNode'

class Add < BinaryNode
  def visit(visitor)
    visitor.visit_add(self) # tell visitor to handle addition
  end
end

class Divide < BinaryNode
  def visit(visitor)
    visitor.visit_divide(self) # tell visitor to handle division
  end
end

class Exponentiate < BinaryNode
  def visit(visitor)
    visitor.visit_exponentiate(self) # tell visitor to handle exponentiation
  end
end

class Modulo < BinaryNode
  def visit(visitor)
    visitor.visit_modulo(self) # tell visitor to handle modulation
  end
end

class Multiply < BinaryNode
  def visit(visitor)
    visitor.visit_multiply(self) # tell visitor to handle multiplication
  end
end

class Negate < UnaryNode
  def visit(visitor)
    visitor.visit_negate(self) # tell visitor to handle negation
  end
end

class Subtract < BinaryNode
  def visit(visitor)
    visitor.visit_subtract(self) # tell visitor to handle subtraction
  end
end