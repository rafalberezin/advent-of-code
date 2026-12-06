import gleam/int
import gleam/list
import gleam/result
import gleam/string
import lib/range

const wildcard = "?"

pub fn part1(lines: List(String)) -> Result(String, String) {
  lines
  |> list.map(minimize)
  |> int.sum()
  |> int.to_string()
  |> Ok
}

pub fn part2(lines: List(String)) -> Result(String, String) {
  lines |> string.concat() |> minimize() |> int.to_string() |> Ok
}

fn minimize(line: String) -> Int {
  let max_size = string.length(line)
  let chars = line |> string.split("")

  range.ascending(1, max_size)
  |> list.find(fn(size) {
    let groups = list.sized_chunk(chars, size) |> list.transpose()

    groups
    |> list.all(match_group)
  })
  |> result.unwrap(max_size)
}

fn match_group(group: List(String)) -> Bool {
  case group |> list.filter(fn(c) { c != wildcard }) {
    [] -> True
    [first, ..rest] -> list.all(rest, fn(c) { c == first })
  }
}
