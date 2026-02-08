class And
  attr_reader :left, :right
  
  def initialize(left, right)
    @left = left # left boolean operand (any AST node)
    @right = right # right boolean operand (any AST node)
  end
  
  def visit(visitor)
    visitor.visit_and(self) # tell visitor to handle logical and
  end
end