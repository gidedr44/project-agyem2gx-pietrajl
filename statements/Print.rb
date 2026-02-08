class Print
    attr_reader :statement_to_print

    def initialize(statement_to_print)
        @statement_to_print = statement_to_print
    end

    def visit(visitor)
        visitor.visit_print(self)
    end
end