import gleam/bit_array
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/pair
import gleam/result
import lib/frequency
import lib/input
import lib/range

const waypoints = "roygbv"

const start = 0

pub fn part1(lines: List(String)) -> Result(String, String) {
  use #(path, size) <- result.map(init_data(lines))

  path
  |> path_length(start, size)
  |> int.to_string()
}

fn dist(from: Int, to: Int, size: Int) -> Int {
  { to - from + size - 1 } % size + 1
}

fn path_length(path: List(Int), start: Int, size: Int) -> Int {
  path
  |> list.fold(#(start, 0), fn(acc, to) {
    let #(from, total) = acc
    #(to, total + dist(from, to, size))
  })
  |> pair.second()
}

pub fn part2(lines: List(String)) -> Result(String, String) {
  use #(path, size) <- result.map(init_data(lines))

  let freq = frequency.from_list(path)
  let best_order = build_best_order(size)

  best_order
  |> list.fold(#(start, 0), fn(acc, index) {
    let #(prev, total) = acc

    case dict.get(freq, index) {
      Ok(count) -> #(
        index,
        total + dist(prev, index, size) + { count - 1 } * size,
      )
      Error(Nil) -> acc
    }
  })
  |> pair.second()
  |> int.to_string()
}

fn init_data(lines: List(String)) -> Result(#(List(Int), Int), String) {
  use chars <- result.try(input.chars(lines))

  let lookup = build_lookup(waypoints)
  let size = dict.size(lookup)

  use path <- result.map(parse_input(chars, lookup, []))

  #(path, size)
}

fn build_lookup(order: String) -> Dict(Int, Int) {
  order
  |> bit_array.from_string()
  |> fold_bytes(#(dict.new(), 0), fn(acc, byte) {
    let #(lookup, next_index) = acc
    #(dict.insert(lookup, byte, next_index), next_index + 1)
  })
  |> pair.first()
}

fn fold_bytes(bits: BitArray, acc: a, f: fn(a, Int) -> a) -> a {
  case bits {
    <<byte, rest:bytes>> -> fold_bytes(rest, f(acc, byte), f)
    _ -> acc
  }
}

fn parse_input(
  bits: BitArray,
  lookup: Dict(Int, Int),
  acc: List(Int),
) -> Result(List(Int), String) {
  case bits {
    <<>> -> Ok(list.reverse(acc))
    <<byte, rest:bytes>> -> {
      case dict.get(lookup, byte) {
        Ok(i) -> parse_input(rest, lookup, [i, ..acc])
        Error(Nil) -> Error("unknown waypoint byte")
      }
    }
    _ -> Error("input is not whole bytes")
  }
}

fn build_best_order(size: Int) -> List(Int) {
  case size <= 0 {
    True -> []
    False -> [0, ..range.descending(size - 1, 1)]
  }
}
