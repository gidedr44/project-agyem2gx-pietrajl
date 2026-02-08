class Equals
  attr_reader :left, :right
  
  def initialize(left, right)
    @left = left  # left operand to compare (any AST node)
    @right = right # right operand to compare (any AST node)
  end
  
  def visit(visitor)
    visitor.visit_equals(self) # tell visitor to handle equal comparisons
  end
end