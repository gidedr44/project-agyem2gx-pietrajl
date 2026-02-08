class Runtime
    def initialize
        @variables = {}
    end

    def get(name)
        @variables[name]
    end

    def set(name, value)
        @variables[name] = value
    end
end