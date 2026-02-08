class NotEquals
  attr_reader :left, :right
  
  def initialize(left, right)
    @left = left # left operand to compare (any AST node)
    @right = right # right operand to compare (any AST node)
  end
  
  def visit(visitor)
    visitor.visit_not_equals(self) # tell visitor to handle not equal comparisons
  end
end