class Assignment
    attr_reader :assigner, :assignee

    def initialize(assigner, assignee)
        @assigner = assigner # variable name
        @assignee = assignee # value
    end

    def visit(visitor)
        visitor.visit_assign(self)
    end
end