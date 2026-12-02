import gleam/dict
import gleam/list
import gleam/option.{None, Some}
import gleam/result

pub type Frequency(a) =
  dict.Dict(a, Int)

pub fn new() -> Frequency(a) {
  dict.new()
}

pub fn from_list(items: List(a)) -> Frequency(a) {
  list.fold(items, dict.new(), fn(freq, item) {
    let n = dict.get(freq, item) |> result.unwrap(0)
    dict.insert(freq, item, n + 1)
  })
}

pub fn increment(freq: Frequency(a), a) {
  dict.upsert(freq, a, fn(x) {
    case x {
      Some(i) -> i + 1
      None -> 1
    }
  })
}
