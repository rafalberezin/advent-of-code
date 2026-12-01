import gleam/int
import gleam/list
import gleam/result
import gleam/string
import in

pub fn read_stdin_lines(acc: List(String)) -> List(String) {
  case in.read_line() {
    Error(_) -> list.reverse(acc)
    Ok(line) -> read_stdin_lines([string.trim_end(line), ..acc])
  }
}

pub fn ints(lines: List(String)) -> Result(List(Int), String) {
  list.try_map(lines, fn(line) {
    int.parse(line) |> result.replace_error("bad int: " <> line)
  })
}
