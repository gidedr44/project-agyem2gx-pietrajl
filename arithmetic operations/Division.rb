class Divide
  attr_reader :left, :right
  
  def initialize(left, right)
    @left = left # left operand (any AST node)
    @right = right # right operand (any AST node)
  end
  
  def visit(visitor)
    visitor.visit_divide(self) # tell visitor to handle division
  end
end