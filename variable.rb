class Variable
  attr_reader :name
  
  def initialize(name)
    @name = name # Variable name
  end
  
  def visit(visitor)
    visitor.visit_variable(self) # tell visitor to handle Variable
  end
end