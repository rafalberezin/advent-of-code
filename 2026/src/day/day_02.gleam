import gleam/bit_array
import gleam/dict
import gleam/int
import gleam/list
import gleam/order
import gleam/pair
import gleam/result
import input
import lib/frequency

// What the fuck is going on in this language???

type Lookup =
  dict.Dict(String, Int)

const waypoints = ["r", "o", "y", "g", "b", "v"]

// for part 2
// const best_order = ["r", "v", "b", "g", "y", "o"]
// const best_order = [0, 5, 4, 3, 2, 1]

const start = 0

pub fn part1(lines: List(String)) -> Result(String, String) {
  use chars <- result.try(input.chars(lines))
  let lookup = make_lookup(waypoints)

  Ok(
    fold_bytes(chars, #(start, 0), fn(acc, to) {
      let #(from, dist) = acc
      let res =
        walk(lookup, from, bit_array.to_string(<<to>>) |> result.unwrap("r"))
      echo acc
      echo res
      #(res.1, res.0 + dist)
    })
    |> pair.second()
    |> int.to_string(),
  )
}

fn walk(lookup: Lookup, from: Int, to: String) -> #(Int, Int) {
  let to_index =
    dict.get(lookup, to)
    |> result.unwrap(from)

  let dist = to_index - from
  case dist <= 0 {
    False -> #(dist, to_index)
    True -> #(dist + 6, to_index)
  }
}

pub fn part2(lines: List(String)) -> Result(String, String) {
  use chars <- result.try(input.chars(lines))
  let lookup = make_lookup(waypoints)

  let moves =
    fold_bytes(chars, frequency.new(), fn(freq, char) {
      frequency.increment(freq, char)
    })
    |> dict.to_list()
    |> list.map(fn(a) {
      let #(char_code, count) = a
      let char = case bit_array.to_string(<<char_code>>) {
        Ok(val) -> val
        Error(err) -> panic(err)
      }

      let index = case dict.get(lookup, char) {
        Ok(val) -> val
        Error(err) -> panic(err)
      }

      #(index, count)
    })
    |> list.sort(by: fn(a, b) {
      case a.0, b.0 {
        0, _ -> order.Lt
        _, 0 -> order.Gt
        _, _ -> int.compare(b.0, a.0)
      }
    })

  let wraps =
    moves
    |> echo
    |> list.map(fn(a) { { a.1 - 1 } * 6 })
    |> echo
    |> int.sum()
    |> echo

  let changes_res =
    moves
    |> list.map(fn(a) { pair.map_second(a, fn(_) { 0 }) })
    |> echo
    |> list.reduce(fn(a, b) {
      let dist = b.0 - a.0
      case dist <= 0 {
        False -> #(b.0, a.1 + dist)
        True -> #(b.0, a.1 + dist + 6)
      }
    })

  let changes = case changes_res {
    Ok(val) -> val.1
    Error(err) -> panic(err)
  }

  echo changes

  let start_r = case moves |> list.first() {
    Ok(#(0, _)) -> 6
    Error(_) -> 0
    _ -> 0
  }

  echo start_r

  Ok(wraps + changes + start_r |> int.to_string())
}

fn make_lookup(order: List(String)) -> Lookup {
  list.index_fold(order, dict.new(), dict.insert)
}

fn fold_bytes(bits: BitArray, acc: a, f: fn(a, Int) -> a) -> a {
  case bits {
    <<byte, rest:bytes>> -> fold_bytes(rest, f(acc, byte), f)
    _ -> acc
  }
}
