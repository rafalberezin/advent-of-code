import day/day_01

@external(erlang, "erlang", "monotonic_time")
fn monotonic_time(unit: Unit) -> Int

type Unit {
  Microsecond
}

pub fn run(
  day: Int,
  part: Int,
  lines: List(String),
) -> #(Result(String, String), Int) {
  case day, part {
    // 1, 1 -> time(day_01.part1, lines)
    // 1, 2 -> time(day_01.part2, lines)
    _, _ -> #(Error("not implemented"), 0)
  }
}

fn time(f: fn(List(String)) -> a, lines: List(String)) -> #(a, Int) {
  let start = monotonic_time(Microsecond)
  let result = f(lines)
  #(result, monotonic_time(Microsecond) - start)
}
