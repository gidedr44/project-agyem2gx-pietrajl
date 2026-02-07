class Divide
  attr_reader :left, :right
  
  def initialize(left, right)
    @left = left
    @right = right
  end
  
  def visit(visitor)
    visitor.visit_divide(self)
  end
end