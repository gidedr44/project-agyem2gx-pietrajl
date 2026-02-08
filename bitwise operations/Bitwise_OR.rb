class BitwiseOr
  attr_reader :left, :right
  
  def initialize(left, right)
    @left = left # left integer operand (any AST node)
    @right = right # right integer operand (any AST node)
  end
  
  def visit(visitor)
    visitor.visit_bitwise_or(self) # tell visitor to handle bitwise or
  end
end