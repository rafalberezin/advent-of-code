import gleam/bool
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
  group
  |> list.fold_until(wildcard, fn(acc, element) {
    use <- bool.guard(element == wildcard, list.Continue(acc))
    use <- bool.guard(element == acc, list.Continue(acc))
    use <- bool.guard(acc == wildcard, list.Continue(element))
    list.Stop("")
  })
  != ""
}

pub fn part2(lines: List(String)) -> Result(String, String) {
  lines |> string.concat() |> minimize() |> int.to_string() |> Ok
}
