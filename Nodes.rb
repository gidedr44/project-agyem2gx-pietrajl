# Nodes.rb
require_relative 'nodes/BinaryNode'
require_relative 'nodes/UnaryNode'

# Load all consolidated files
require_relative 'primitives'
require_relative 'variable'

# Load operations from Operations directory
require_relative 'Operations/arithmetic'
require_relative 'Operations/bitwise'
require_relative 'Operations/logical'
require_relative 'Operations/relational'
require_relative 'Operations/casting'

require_relative 'statements'