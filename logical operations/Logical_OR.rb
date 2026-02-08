class Or
  attr_reader :left, :right
  
  def initialize(left, right)
    @left = left # left boolean operand (any AST node)
    @right = right # right boolean operand (any AST node)
  end
  
  def visit(visitor)
    visitor.visit_or(self) # tell visitor to handle logical or
  end
end