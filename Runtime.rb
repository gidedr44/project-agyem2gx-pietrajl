class Runtime
  def initialize
    @variables = {}   # variable name - primitive value
    @functions = {}   # function name - Function def node
  end

  def get(name)
    unless @variables.key?(name)
      raise "Undefined variable '#{name}'"
    end
    @variables[name]
  end

  def set(name, value)
    @variables[name] = value
  end

  def define_function(name, node)
    @functions[name] = node
  end

  def get_function(name)
    @functions[name]
  end

  def all_functions
    @functions # just expose the whole hash for copying
  end
end