class Or
  attr_reader :left, :right
  
  def initialize(left, right)
    @left = left
    @right = right
  end
  
  def visit(visitor)
    visitor.visit_or(self)
  end
end