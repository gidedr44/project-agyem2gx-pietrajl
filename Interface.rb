require 'curses'
include Curses
require_relative 'Parser'
require_relative 'Evaluator'
require_relative 'Lexer'
require_relative 'Runtime'
require_relative 'Nodes'

# SUBCLASS OF EVALUATOR to capture output from print stmts in a buffer string instead of printing to the console
class BufferedEvaluator < Evaluator
  attr_reader :print_buffer
 
  def initialize(runtime)
    super                  # call Evaluator's initialize to set up @runtime
    @print_buffer = ""     # starts empty; visit_print appends to this

    # Since our default Evaluator calls puts whenever a user's code has a print statement,
    # we override that behavior by instead append the printed value to a buffer string
  end
 
  # called whenever the AST contains a Print node
  # instead of printing it. The method still returns Null_Primitive to match
  # the contract of the base class.
  def visit_print(node)
    value = node.statement_to_print.visit(self) # get value
    @print_buffer += value.raw_value.to_s + "\n" # store as string
    Null_Primitive.new # returns null to satisfy visit_print
  end
end

# MYSTERY SOLVER INTERFACE
class Interface
  # named constants for keycodes 
  BACKSPACE = 127
  ENTER = 10
  CTRL_R = 18
  CTRL_A = 1
  CTRL_X = 24   # Ctrl+X quits
  CTRL_D = 4    # Ctrl+D clears all test cases

  def initialize(mystery_file)
    @mystery = load_mystery(mystery_file) # load the mystery function

    @test_cases = [] # holds every case the user has added
    # each entry is a hash: { params: {a: "3", b: "5"}, expected: "4", actual: "?" }
    # converts them to the right primitive type before evaluation
    # the "actual" field is filled in after running the user's code

    @user_code = "# write your solution code here\n" # the text currently in the editor
    @output = "Press Ctrl+R to run, Ctrl+A to add, Ctrl+D to clear all, Ctrl+X to quit."
    @error = nil

    @print_output = "" # captures output from print statements in user code
    # its reset to "" at the start of each run so we only show current output

    init_screen
    start_color
    curs_set(1) # visible cursor - so the user can see where they are in the editor
    cbreak # retrieve keys pressed without waiting for user to press enter
    noecho # don't print keys pressed by the user automatically, we will handle it ourselves

    # define color pairs
    init_pair(1, COLOR_CYAN,    COLOR_BLACK)   # window headers and labels
    init_pair(2, COLOR_GREEN,   COLOR_BLACK)   # success messages and prompts
    init_pair(3, COLOR_YELLOW,  COLOR_BLACK)   # editor title bar and hints
    init_pair(4, COLOR_RED,     COLOR_BLACK)   # error messages and wrong answers
    init_pair(5, COLOR_MAGENTA, COLOR_BLACK)   # table column headers

    # get width and height of the terminal
    @height = lines
    @width  = cols

    # WINDOW LAYOUT
    #   @table_h  rows  — test case table (top left)
    #   @input_h  rows  — controls panel  (top right, same height as table)
    #   @editor_h rows  — code editor     (middle, full width)
    #   @output_h rows  — output/error messages panel    (bottom, full width)
    @table_h = 10
    @input_h = @table_h
    @output_h = 5
    @editor_h = @height - @table_h - @output_h

    # readable message if the terminal is too small
    if @editor_h < 3
      close_screen
      abort "Terminal too small! —> need at least #{@table_h + @output_h + 3} rows (have #{@height})."
    end
    if @width < 40
      close_screen
      abort "Terminal too narrow! —> need at least 40 columns (have #{@width})."
    end

    half = @width / 2 # split the width in half for the top two panels
    @table_win = Window.new(@table_h, half, 0, 0) # test case table (top left)
    @input_win = Window.new(@input_h, half, 0, half) # controls panel (top right)
    @editor_win = Window.new(@editor_h, @width, @table_h, 0) # code editor (middle)
    @output_win = Window.new(@output_h, @width, @table_h + @editor_h, 0) # output/error messages (bottom)

    # tells curses to deliver stuff like arrow keys as single integer constants like KEY_UP
    @editor_win.keypad(true)
    @input_win.keypad(true)

    # track where the user is in the editor for cursor movement and text editing
    # row 0 is the first line of the string
    # col 0 is before the first character
    @editor_row = 0
    @editor_col = 0

    # Maximum number of test cases that fit in the table
    @max_test_cases = @table_h - 3
  end

  # RUNS IT ALL
  # called by the script at the bottom & runs the main loop and guarantees cleanup
  def run
    main_loop
  ensure
    # close each window, suppresses errors if a window wasn't created
    [@table_win, @input_win, @editor_win, @output_win].each do |w|
      w.close rescue nil
    end
    # close_screen restores the terminal to its normal state - re-enables echo, shows the cursor, etc
    close_screen
  end


  private # EVERYTHING BELOW THIS IS PRIVATE TO THE CLASS

  # THE MAIN LOOP
  def main_loop
    loop do
      draw_all                  # redraw every panel before waiting for input
      ch = @editor_win.getch    # block here until the user presses a key
 
      case ch
      when CTRL_X               # Ctrl+X = quit
        break                   # exit the loop - run's ensure block cleans up
 
      when CTRL_R               # keycode 18 = Ctrl+R (run the user code)
        run_user_code
 
      when CTRL_A               # keycode 1  = Ctrl+A (add new case)
        collect_new_case

      when CTRL_D               # Ctrl+D = clear all test cases
        clear_all_cases
 
      when Curses::KEY_RESIZE   # Terminal resized
        recreate_windows        # Window resizing
        draw_all                # Force immediate redraw
 
      else
        # any other key is treated as editor input
        # enter to add a new line, or arrow keys to move the cursor
        handle_editor_input(ch)
      end
    end
  end

  # Clears all test cases and updates the output message
  def clear_all_cases
    @test_cases = []
    @error = nil
    @output = "All test cases cleared. Press Ctrl+A to add new ones."
    draw_all
  end

  # HANDLES EDITOR INPUT
  def handle_editor_input(ch)
    # split the code into an array of lines so we can address individual rows
    # we rejoin them with lines.join at the end of each branch
    lines = @user_code.lines
 
    case ch
    when String
 
      if ch.ord == BACKSPACE || ch.ord == 8 # BACKSPACE
        if @editor_col > 0
          # delete the character immediately to the left of the cursor
          lines[@editor_row][@editor_col - 1] = ''
          @editor_col -= 1
        elsif @editor_row > 0
          # cursor is at the start of a line — merge this line onto the end of the previous one 
          # and move the cursor to the join point
          prev_len = lines[@editor_row - 1].chomp.length
          lines[@editor_row - 1] = lines[@editor_row - 1].chomp + (lines[@editor_row] || '')
          lines.delete_at(@editor_row)
          @editor_row -= 1
          @editor_col = prev_len
        end
        @user_code = lines.join
 
      elsif ch.ord == ENTER   # ENTER / NEWLINE
        # split the current line at the cursor position:
        #   before - stays on the current row (with a newline appended)
        #   after  - becomes the new row below
        before = lines[@editor_row] ? lines[@editor_row][0, @editor_col] : ''
        after  = lines[@editor_row] ? lines[@editor_row][@editor_col..] || '' : ''
        lines[@editor_row] = before + "\n"
        lines.insert(@editor_row + 1, after)
        @user_code  = lines.join
        @editor_row += 1
        @editor_col  = 0
 
      elsif ch.ord >= 32 && ch.ord <= 126   # ANY PRINTABLE ASCII CHARACTER
        # insert the character at the cursor position and then advance the cursor
        lines[@editor_row] ||= "\n"
        lines[@editor_row].insert(@editor_col, ch)
        @user_code  = lines.join
        @editor_col += 1
      end
 
    when Integer   # special keys delivered as integers by curses keypad mode
      case ch
      
      when Curses::KEY_BACKSPACE, BACKSPACE, 8
        if @editor_col > 0
          lines[@editor_row][@editor_col - 1] = ''
          @editor_col -= 1
        elsif @editor_row > 0
          prev_len = lines[@editor_row - 1].chomp.length
          lines[@editor_row - 1] = lines[@editor_row - 1].chomp + (lines[@editor_row] || '')
          lines.delete_at(@editor_row)
          @editor_row -= 1
          @editor_col = prev_len
        end
        @user_code = lines.join

      when ENTER   # ENTER
        before = lines[@editor_row] ? lines[@editor_row][0, @editor_col] : ''
        after  = lines[@editor_row] ? lines[@editor_row][@editor_col..] || '' : ''
        lines[@editor_row] = before + "\n"
        lines.insert(@editor_row + 1, after)
        @user_code = lines.join
        @editor_row += 1
        @editor_col = 0
 
      when Curses::KEY_UP
        @editor_row -= 1 if @editor_row > 0
        # after moving rows the column might now be past the end of the shorter line
        max_col     = (lines[@editor_row]&.chomp&.length || 0)
        @editor_col = @editor_col.clamp(0, max_col)
 
      when Curses::KEY_DOWN
        @editor_row += 1 if @editor_row < lines.length - 1
        max_col     = (lines[@editor_row]&.chomp&.length || 0)
        @editor_col = @editor_col.clamp(0, max_col)
 
      when Curses::KEY_LEFT
        if @editor_col > 0
          @editor_col -= 1
        elsif @editor_row > 0
          # wrap to the end of the previous line
          @editor_row -= 1
          @editor_col  = lines[@editor_row]&.chomp&.length || 0
        end
 
      when Curses::KEY_RIGHT
        max_col = lines[@editor_row]&.chomp&.length || 0
        if @editor_col < max_col
          @editor_col += 1
        elsif @editor_row < lines.length - 1
          # wrap to the start of the next line
          @editor_row += 1
          @editor_col  = 0
        end
      end
    end
  end

  def recreate_windows
    # Close old windows (ignore errors if already closed)
    [@table_win, @input_win, @editor_win, @output_win].each do |w|
      w.close rescue nil
    end

    # Get new terminal dimensions
    @height = lines
    @width  = cols

    # Recalculate layout (same as in initialize)
    @table_h = 10
    @input_h = @table_h
    @output_h = 5
    @editor_h = @height - @table_h - @output_h

    # Validate size again
    if @editor_h < 3 || @width < 40
      close_screen
      abort "Terminal too small after resize."
    end

    half = @width / 2
    @table_win = Window.new(@table_h, half, 0, 0)
    @input_win = Window.new(@input_h, half, 0, half)
    @editor_win = Window.new(@editor_h, @width, @table_h, 0)
    @output_win = Window.new(@output_h, @width, @table_h + @editor_h, 0)

    # Re‑enable keypad for input windows
    @editor_win.keypad(true)
    @input_win.keypad(true)

    # Recompute max test cases
    @max_test_cases = @table_h - 3
  end

  # ADDING A NEW TEST CASE
  def collect_new_case
    # Check if we have room for more test cases
    if @test_cases.size >= @max_test_cases
      @error = "Cannot add more test cases. Maximum #{@max_test_cases} reached. Press Ctrl+D to clear."
      @output = ""
      draw_all
      return
    end

    params = {}   # built up one param at a time as the user fills in the form
 
    @mystery[:param_names].each_with_index do |name, i|
      buffer = ''              # accumulates the characters typed for this field
      type   = @mystery[:param_types][i]
 
      # keep reading keys until the user presses ENTER for this field
      loop do
        @input_win.clear
        @input_win.setpos(1, 0)
        @input_win.attron(color_pair(2)) do
          @input_win.addstr(" Add Test Case  [Enter]=next".ljust(@width - @width / 2, ' '))
        end
        @input_win.setpos(2, 0)
        @input_win.addstr("\u2500" * (@width - @width / 2 - 1))
 
        # show params already confirmed above the current prompt so the user
        # can see what they have entered so far
        params.each_with_index do |(pname, pval), j|
          @input_win.setpos(j + 3, 2)
          # Show the raw string, will convert later for display
          @input_win.addstr("#{pname}: #{pval}".ljust(@width - @width / 2 - 2, ' '))
        end
 
        # current field prompt with the growing buffer
        @input_win.setpos(params.size + 3, 1)
        @input_win.addstr("#{name} (#{type}): #{buffer}")
        @input_win.refresh   # must refresh this window individually here because
                              # we are inside a nested loop, not inside draw_all
 
        c = @input_win.getch
        case c
        when ENTER            then break         # ENTER — accept the current buffer
        when BACKSPACE        then buffer.chop!  # BACKSPACE — remove last character
        when String           then buffer += c if c.ord >= 32   # any printable character
        end
      end
 
      params[name] = buffer   # store the confirmed value for this parameter
    end
 
    # run the reference implementation with these params to find the expected return value
    expected = run_reference(params)
    @test_cases << { params: params, expected: expected, actual: '?' }
    @error  = nil
    @output = "Test case added. Expected: #{expected}"
 
  rescue => e
    # if the mystery file has a bug or the reference implementation raises an error for these params, we
    # show the error in the output panel instead of crashing
    @error = "Failed to add case: #{e.message}"
  end

  # EVALUATE USER CODE
  def run_user_code
    @error        = nil
    @print_output = ""   # discard output from any previous run
 
    # If there are test cases, evaluate against them and update actual results
    if @test_cases.any?
      update_actual_results
      passed = @test_cases.count { |tc| tc[:actual].to_s == tc[:expected].to_s }
      total  = @test_cases.size
      @output = "#{passed}/#{total} test(s) passed."
    else
      # No test cases – just evaluate the user's code to see its output/result
      begin
        # Create a fresh runtime
        rt = Runtime.new
        tokens = Lexer.new(@user_code).lex
        ast = Parser.new(tokens).parse
        evaluator = BufferedEvaluator.new(rt)
        result = ast.visit(evaluator)
        @print_output = evaluator.print_buffer
        # If there’s a result (and not null), optionally show it
        if result && !result.is_a?(Null_Primitive)
          @output = "Code ran. Result: #{result.raw_value}"
        else
          @output = "Code ran successfully."
        end
      rescue => e
        @error = e.message
        @output = ""
      end
    end
 
    draw_all   # force an immediate redraw so the results appear right away
  end
 
  # iterates over every test case and fills in the :actual field by running the user's code with that case's params
  # if evaluation raises an error we mark that case as "ERR" and store the message so draw_output can display it
  def update_actual_results
    @test_cases.each do |tc|
      begin
        result, printed = run_code(@user_code, tc[:params])
        tc[:actual]    = result.raw_value.to_s
        @print_output += printed   # accumulate print output across all cases
      rescue => e
        tc[:actual] = "ERR"
        @error      = e.message
      end
    end
  end

  # ACTUALLY RUNS THE CODE THROUGH Lexer -> Parser -> Evaluator and returns the result
  def run_code(source, params_hash)
    rt = Runtime.new  # uses a fresh Runtime for every call to make test cases isolated

    # inject each parameter into the runtime as a correctly-typed primitive.
    # the string values from the input form are converted by transform_to_primitive helper
    params_hash.each do |name, val|
      idx  = @mystery[:param_names].index(name)
      type = @mystery[:param_types][idx]
      rt.set(name.to_s, transform_to_primitive(val, type))
    end
 
    tokens    = Lexer.new(source).lex
    ast       = Parser.new(tokens).parse
    evaluator = BufferedEvaluator.new(rt)   # captures print output instead of writing to stdout
    result    = ast.visit(evaluator)
    [result, evaluator.print_buffer]
  end

  # TRANSFORMS A STRING VALUE -> CORRECT PRIMITIVE TYPE
  def transform_to_primitive(val, type)
    # converts a raw string typed into the input form into the matching primitive type for the language
    # the type string comes from the first line of the mystery file
    case type
    when 'int'   then Int_Primitive.new(val.to_i)
    when 'float' then Float_Primitive.new(val.to_f)
    when 'bool'  then Boolean_Primitive.new(val.strip == 'true' || val.strip == 'True'|| val.strip == 'TRUE')
    else              String_Primitive.new(val.to_s)
    end
  end

  # Helper that returns the string representation of a parameter value after coercion
  # Used in draw_table to show the actual value that will be used in evaluation
  def display_coerced_value(param_name, raw_string)
    idx = @mystery[:param_names].index(param_name)
    type = @mystery[:param_types][idx]
    primitive = transform_to_primitive(raw_string, type)
    primitive.raw_value.to_s
  end

  # RUNS THE REFERENCE IMPLEMENTATION
  def run_reference(params)
    # runs the hidden reference implementation to compute the expected return value for a given set of params
    # the underscore signals that we ignore any print output from the reference code
    result, _printed = run_code(@mystery[:reference], params)
    result.raw_value.to_s
  rescue => e
    "ERR: #{e.message}"
  end

  # LOAD MYSTERY FILE
  def load_mystery(file)
    # Format of mystery file (example):
    #   int int
    #   sum = a + b
    #   sum / 2
    lines = File.readlines(file).map(&:chomp)
    types_line  = lines[0].split                 # ["int", "int"]
    param_names = lines[1].split.map(&:to_sym)   # [:a, :b]
    # implementation starts at line 3 (index 2)
    implementation = lines[2..-1].join('; ')     # "sum = a + b; sum / 2"
    {
      param_names: param_names,
      param_types: types_line,
      reference:   implementation,
      path:        file
    }
  end

  # DRAWING FUNCTIONS - each panel has its own draw_ method that gets called by draw_all in the main loop

  # DRAW ALL PANELS
  def draw_all
    draw_table
    draw_input_hint
    draw_editor
    draw_output
    # we refresh all four windows together at the end of draw_all so the screen updates in one batch
    @table_win.refresh
    @input_win.refresh
    @editor_win.refresh
    @output_win.refresh
    @editor_win.setpos(@editor_row + 1, @editor_col + 2)
  end

  # DRAW TABLE
  def draw_table # draws the test case table in the top-left window
    @table_win.clear
    pnames = @mystery[:param_names]   # e.g. [:a, :b]
    col_w  = 8                        # fixed column width for neat alignment
 
    # title - shows which mystery file is loaded
    @table_win.setpos(0, 0)
    #@table_win.attron(color_pair(1)) do
    #  @table_win.addstr("#{File.basename(@mystery[:path])} loaded".ljust(@width / 2, ' '))
    #end
 
    # column header row: "a       b       expected  actual"
    @table_win.setpos(1, 0)
    @table_win.attron(color_pair(5)) do
      header = pnames.map { |p| p.to_s.ljust(col_w) }.join('')
      header += "expected".ljust(col_w) + "  " + "actual".ljust(col_w)
      @table_win.addstr(header.ljust(@width / 2, ' '))
    end
 
    # horizontal divider
    @table_win.setpos(2, 0)
    @table_win.addstr("\u2500" * (@width / 2))
 
    # one row per test case, stop early if the table window's full so we don't write outside the window's bounds
    @test_cases.each_with_index do |tc, i|
      break if i + 3 >= @table_h
      @table_win.setpos(i + 3, 0)
 
      # build the row string - param values, then expected, then actual placeholder
      row = pnames.map { |p| display_coerced_value(p, tc[:params][p]).ljust(col_w) }.join('')
      row += tc[:expected].to_s.ljust(col_w)
      actual = tc[:actual] || '?'
      row += actual.to_s.ljust(col_w)
      @table_win.addstr(row.ljust(@width / 2, ' '))
 
      # redraw the actual column in color once we have a real value
      # we overwrite it on top of the plain text we just printed
      unless tc[:actual].nil? || tc[:actual] == '?'
        @table_win.setpos(i + 3, (pnames.size + 1) * col_w)
        pair = tc[:actual].to_s == tc[:expected].to_s ? color_pair(2) : color_pair(4)
        @table_win.attron(pair) do
          @table_win.addstr(actual.to_s.ljust(col_w))
        end
      end
    end
  end

  # DRAW INPUT HINT
  def draw_input_hint # draws the controls reference and mystery function info in the top-right window
    @input_win.clear
 
    @input_win.setpos(1, 0)
    @input_win.attron(color_pair(2)) do
      @input_win.addstr(" Controls".ljust(@width - @width / 2, ' '))
    end
 
    # divider under the title
    @input_win.setpos(2, 0)
    @input_win.addstr("\u2500" * (@width - @width / 2 - 1))
 
    # keybinding reminder
    @input_win.setpos(3, 1)
    @input_win.addstr("Ctrl+A  add test case")
    @input_win.setpos(4, 1)
    @input_win.addstr("Ctrl+R  run code")
    @input_win.setpos(5, 1)
    @input_win.addstr("Ctrl+D  clear all cases")
    @input_win.setpos(6, 1)
    @input_win.addstr("Ctrl+X  quit")
 
    # mystery function signature so the user knows their variable names and types
    @input_win.setpos(8, 0)   # shifted down to make room for extra line
    @input_win.attron(color_pair(1)) { @input_win.addstr(" Params: #{@mystery[:param_names].join(', ')}") }
    @input_win.setpos(9, 0)
    @input_win.attron(color_pair(1)) { @input_win.addstr(" Types:  #{@mystery[:param_types].join(', ')}") }
  end

  # DRAW EDITOR
  def draw_editor # draws the code editor in the middle window
    @editor_win.clear
    @editor_win.box('|', '-')
 
    # title bar printed on top of the border's top edge
    @editor_win.setpos(0, 2)
    @editor_win.attron(color_pair(3)) do
      @editor_win.addstr(" Solution Editor  [Ctrl+R]=Run  [Ctrl+A]=Add Case  [Ctrl+D]=Clear  [Ctrl+X]=Quit ")
    end
 
    # print each line of the user's code
    # pads with spaces to the full column width so previously drawn on that row characters are overwritten
    code_lines = @user_code.lines
    code_lines.each_with_index do |line, i|
      break if i + 1 >= @editor_h - 1   # leave room for the bottom border
      @editor_win.setpos(i + 1, 2)
      @editor_win.addstr(line.chomp.ljust(@width - 4, ' '))
    end
 
    # make it so the cursor is never past the end of the current line or past the last line
    max_row     = [code_lines.length - 1, 0].max
    @editor_row = @editor_row.clamp(0, max_row)
    max_col     = (code_lines[@editor_row]&.chomp&.length || 0)
    @editor_col = @editor_col.clamp(0, max_col)
 
    # position the terminal cursor so the user sees it blinking in the right spot
    # +1 because row 0 of the window is the border, and +2 because cols 0-1 are border + padding
    @editor_win.setpos(@editor_row + 1, @editor_col + 2)
  end

  # DRAW OUTPUT
  def draw_output # draws the output panel at the bottom of the screen
    # Row 1 — status line: pass/fail count, or a prompt before the first run
    # Row 2 — printed output: anything the user's code sent through `print`
    # Row 3 — error message: parse errors, runtime errors, type errors, etc.

    @output_win.clear
 
    # colored title bar
    @output_win.setpos(0, 0)
    @output_win.attron(color_pair(1)) do
      @output_win.addstr(" Output".ljust(@width, ' '))
    end
 
    # Row 1 — status: pass/fail count shown in green, truncated to one line.
    @output_win.setpos(1, 0)
    @output_win.attron(color_pair(2)) do
      @output_win.addstr(" #{@output}".ljust(@width, ' ')[0, @width])
    end
 
    # Row 2 — printed output from `print` statements in user code.
    # an empty string means nothing was printed yet (or no print statements exist)
    @output_win.setpos(2, 0)
    printed_line = @print_output.lines.first&.chomp || ''
    unless printed_line.empty?
      @output_win.attron(color_pair(3)) do
        @output_win.addstr(" printed: #{printed_line}".ljust(@width, ' ')[0, @width])
      end
    end
 
    # Row 3 — error message shown in red.
    # displayed separately from printed output so the user sees both when a runtime error occurs mid-execution
    @output_win.setpos(3, 0)
    if @error
      @output_win.attron(color_pair(4)) do
        @output_win.addstr(" Error: #{@error}".ljust(@width, ' ')[0, @width])
      end
    end
  end

  # ENTRY POINT
  if ARGV.empty?
    # the mystery function file is passed as the first cmd line argument
    puts "Usage: ruby mystery_ui.rb <mystery_file.txt>"
    exit 1
  end
end

Interface.new(ARGV[0]).run