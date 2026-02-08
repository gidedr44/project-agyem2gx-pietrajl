class LessThan
  attr_reader :left, :right
  
  def initialize(left, right)
    @left = left  # left operand (any AST node)
    @right = right  # right operand (any AST node)
  end
  
  def visit(visitor)
    visitor.visit_less_than(self) # tell visitor to handle less than comparison
  end
end