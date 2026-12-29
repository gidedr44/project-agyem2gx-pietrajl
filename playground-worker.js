// Runs the interpreter's own Ruby files in the browser with ruby.wasm.
import { DefaultRubyVM } from "https://cdn.jsdelivr.net/npm/@ruby/wasm-wasi@2.7.1/dist/browser/+esm";

const WASM = "https://cdn.jsdelivr.net/npm/@ruby/3.4-wasm-wasi@2.7.1/dist/ruby.wasm";
const loaded = new Set();
let vm;

// Follow require_relative so the page always runs the real source files.
async function source(path) {
  if (loaded.has(path)) return "";
  loaded.add(path);
  const res = await fetch(path);
  if (!res.ok) throw new Error(`Could not load ${path}`);
  const base = new URL(path);
  let out = "";
  for (const line of (await res.text()).split("\n")) {
    const m = line.match(/^\s*require_relative\s+['"](.+?)['"]/);
    out += m ? await source(new URL(m[1] + ".rb", base).href) : line + "\n";
  }
  return out;
}

const HARNESS = `
class PageOutput
  attr_reader :text
  def initialize = @text = +""
  def write(*parts) = parts.each { |p| @text << p.to_s }
  def puts(*vals) = vals.empty? ? write("\\n") : vals.each { |v| write(v.to_s, "\\n") }
end

def run_program(encoded)
  program = encoded.unpack1("m").force_encoding("UTF-8")
  old, $stdout = $stdout, PageOutput.new
  begin
    tokens = Lexer.new(program).lex
    result = tokens.empty? ? nil : Parser.new(tokens).parse.visit(Evaluator.new(Runtime.new))
    shown = result.nil? || result.is_a?(Null_Primitive) ? "" : result.raw_value.to_s
    status = "ok"
  rescue Exception => e
    status, shown = "error", e.message
  end
  [status, shown, $stdout.text].map { |s| [s].pack("m0") }.join(",")
ensure
  $stdout = old
end
`;

const encode = (s) => btoa(String.fromCharCode(...new TextEncoder().encode(s)));
const decode = (s) => new TextDecoder().decode(Uint8Array.from(atob(s), (c) => c.charCodeAt(0)));

try {
  const compiling = WebAssembly.compileStreaming(fetch(WASM));
  let ruby = "";
  for (const file of ["Lexer.rb", "Parser.rb", "Evaluator.rb"]) {
    ruby += await source(new URL(file, import.meta.url).href);
  }
  ({ vm } = await DefaultRubyVM(await compiling));
  vm.eval(ruby);
  vm.eval(HARNESS);
  postMessage({ type: "ready" });
} catch (e) {
  postMessage({ type: "failed", message: String(e) });
}

onmessage = ({ data }) => {
  try {
    const [status, result, output] = vm
      .eval(`run_program("${encode(data)}")`).toString().split(",").map(decode);
    postMessage({ type: "done", status, result, output });
  } catch (e) {
    postMessage({ type: "done", status: "error", result: String(e.message || e), output: "", broken: true });
  }
};
