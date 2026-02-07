class GreaterThanOrEqual
  attr_reader :left, :right
  
  def initialize(left, right)
    @left = left
    @right = right
  end
  
  def visit(visitor)
    visitor.visit_greater_than_or_equal(self)
  end
end