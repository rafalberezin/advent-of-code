import gleam/list

pub fn descending(from: Int, to: Int) -> List(Int) {
  descending_loop(from, to, [])
}

pub fn ascending(from: Int, to: Int) -> List(Int) {
  descending_loop(to, from, []) |> list.reverse()
}

fn descending_loop(from: Int, to: Int, acc: List(Int)) -> List(Int) {
  case from >= to {
    True -> descending_loop(from, to + 1, [to, ..acc])
    False -> acc
  }
}
