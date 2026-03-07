class BinaryNode
  attr_reader :left, :right, :start_index, :end_index
  
  def initialize(left, right, start_index = nil, end_index = nil)
    @left = left # left integer operand (any AST node)
    @right = right # right integer operand (any AST node)
    @start_index = start_index  # starting index in source code
    @end_index = end_index      # ending index in source code
  end
end