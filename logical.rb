require_relative 'nodes/BinaryNode'
require_relative 'nodes/UnaryNode'

class And < BinaryNode
  def visit(visitor)
    visitor.visit_and(self)
  end
end

class Not < UnaryNode
  def visit(visitor)
    visitor.visit_not(self)
  end
end

class Or < BinaryNode
  def visit(visitor)
    visitor.visit_or(self)
  end
end