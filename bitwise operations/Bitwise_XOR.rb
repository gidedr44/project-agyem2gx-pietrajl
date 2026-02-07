class BitwiseXor
  attr_reader :left, :right
  
  def initialize(left, right)
    @left = left
    @right = right
  end
  
  def visit(visitor)
    visitor.visit_bitwise_xor(self)
  end
end