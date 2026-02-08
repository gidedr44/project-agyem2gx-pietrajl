class Boolean_Primitive
  attr_reader :raw_value
  
  def initialize(raw_value)
    @raw_value = raw_value # Ruby boolean value
  end
  
  def visit(visitor)
    visitor.visit_boolean(self) # tell visitor to handle boolean primitive
  end

  def numeric?
    false  # Just checks if its a number
  end
end