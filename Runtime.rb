class Runtime
  def initialize
    @variables = {}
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
end