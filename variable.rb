class Variable
  attr_reader :name, :start_index, :end_index
  
  def initialize(name, start_index = nil, end_index = nil)
    @name = name # Variable name
    @start_index = start_index
    @end_index = end_index
  end
  
  def visit(visitor)
    visitor.visit_variable(self) # tell visitor to handle Variable
  end
end