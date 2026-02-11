require_relative '../nodes/BinaryNode'
require_relative '../nodes/UnaryNode'

class BitwiseAnd < BinaryNode
  def visit(visitor)
    visitor.visit_bitwise_and(self) # tell visitor to handle bitwise and
  end
end

class BitwiseNot < UnaryNode
  def visit(visitor)
    visitor.visit_bitwise_not(self) # tell visitor to handle bitwise not
  end
end

class BitwiseOr < BinaryNode
  def visit(visitor)
    visitor.visit_bitwise_or(self) # tell visitor to handle bitwise or
  end
end

class BitwiseXor < BinaryNode
  def visit(visitor)
    visitor.visit_bitwise_xor(self) # tell visitor to handle bitwise xor
  end
end

class LeftShift < BinaryNode
  def visit(visitor)
    visitor.visit_left_shift(self) # tell visitor to handle left shift
  end
end

class RightShift < BinaryNode
  def visit(visitor)
    visitor.visit_right_shift(self) # tell visitor to handle right shift
  end
end