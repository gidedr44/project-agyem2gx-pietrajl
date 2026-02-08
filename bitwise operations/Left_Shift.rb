class LeftShift
  attr_reader :left, :right
  
  def initialize(left, right)
    @left = left # integer to shift (any AST node)
    @right = right # shift amount (any AST node)
  end
  
  def visit(visitor)
    visitor.visit_left_shift(self) # tell visitor to handle left shift
  end
end