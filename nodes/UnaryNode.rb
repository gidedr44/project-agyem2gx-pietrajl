class UnaryNode
  attr_reader :value, :start_index, :end_index
  
  def initialize(value, start_index = nil, end_index = nil)
    @value = value # integer value (any AST node)
    @start_index = start_index  # starting index in source code
    @end_index = end_index      # ending index in source code
  end
end