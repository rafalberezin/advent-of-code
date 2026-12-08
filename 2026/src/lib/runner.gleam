import gleam/int
import gleam/string
import solve/day_01
import solve/day_02
import solve/day_03
import solve/day_04
import solve/day_05
import solve/day_06
import solve/day_08

@external(erlang, "erlang", "monotonic_time")
fn monotonic_time(unit: Unit) -> Int

type Unit {
  Microsecond
}

pub fn run(
  day: Int,
  part: Int,
  lines: List(String),
) -> #(Result(String, String), String) {
  case day, part {
    1, 1 -> time(day_01.part1, lines)
    1, 2 -> time(day_01.part2, lines)
    2, 1 -> time(day_02.part1, lines)
    2, 2 -> time(day_02.part2, lines)
    3, 1 -> time(day_03.part1, lines)
    3, 2 -> time(day_03.part2, lines)
    4, 1 -> time(day_04.part1, lines)
    4, 2 -> time(day_04.part2, lines)
    5, 1 -> time(day_05.part1, lines)
    5, 2 -> time(day_05.part2, lines)
    6, 1 -> time(day_06.part1, lines)
    6, 2 -> time(day_06.part2, lines)
    8, 1 -> time(day_08.part1, lines)
    8, 2 -> time(day_08.part2, lines)
    _, _ -> #(Error("not implemented"), "0s")
  }
}

fn time(f: fn(List(String)) -> a, lines: List(String)) -> #(a, String) {
  let start = monotonic_time(Microsecond)
  let result = f(lines)
  #(result, monotonic_time(Microsecond) - start |> format_time)
}

fn format_time(time: Int) -> String {
  case time {
    t if t < 1000 -> int.to_string(t) <> "μs"
    t if t < 1_000_000 -> fixed(t, 1000) <> "ms"
    t -> fixed(t, 1_000_000) <> "s"
  }
}

fn fixed(n: Int, scale: Int) -> String {
  let whole = n / scale
  let fract = { n % scale } / { scale / 1000 }

  int.to_string(whole)
  <> "."
  <> int.to_string(fract)
  |> string.pad_start(3, "0")
}
