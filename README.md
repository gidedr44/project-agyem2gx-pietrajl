# A programming language written in Ruby

An interpreter with its own lexer, recursive descent parser and evaluator, plus a terminal puzzle game built on it.

**Try it in your browser:** https://gidedr44.github.io/project-agyem2gx-pietrajl/

Built by Gideon Agyemang Prempeh and Julie Pietrak for CS 430 at James Madison University.

- `Lexer.rb`, `Parser.rb`, `Evaluator.rb`: the language. The grammar is in `grammar/grammar.bnf`.
- `Interface.rb`: the terminal interface (Ruby 3 and the `curses` gem). You work out a hidden function from its inputs and outputs.
- `index.html`, `playground-worker.js`: the web page, which runs the same Ruby files with [ruby.wasm](https://github.com/ruby/ruby.wasm).
