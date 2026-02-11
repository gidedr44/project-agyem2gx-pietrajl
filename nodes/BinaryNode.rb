class BinaryNode
  attr_reader :left, :right
  
  def initialize(left, right)
    @left = left # left integer operand (any AST node)
    @right = right # right integer operand (any AST node)
  end
  
  def visit(visitor)
    # Subclasses will override this
  end
end