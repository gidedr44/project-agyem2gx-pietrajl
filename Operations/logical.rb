require_relative '../nodes/BinaryNode'
require_relative '../nodes/UnaryNode'

class And < BinaryNode
  def visit(visitor)
    visitor.visit_and(self) # tell visitor to handle logical and
  end
end

class Not < UnaryNode
  def visit(visitor)
    visitor.visit_not(self) # tell visitor to handle logical not
  end
end

class Or < BinaryNode
  def visit(visitor)
    visitor.visit_or(self) # tell visitor to handle logical or
  end
end