class UnaryNode
  attr_reader :value
  
  def initialize(value)
    @value = value # integer value (any AST node)
  end
  
  def visit(visitor)
    # Subclasses will override this
  end
end