import gleam/dict
import gleam/int
import gleam/list
import gleam/order
import gleam/pair
import gleam/result
import lib/input

pub fn part1(lines: List(String)) -> Result(String, String) {
  use ints <- result.try(input.ints(lines))

  top3_product(ints, by: fn(a, b) { int.compare(b.1, a.1) })
  |> result.map(int.to_string)
}

pub fn part2(lines: List(String)) -> Result(String, String) {
  use ints <- result.try(input.ints(lines))

  top3_product(ints, by: fn(a, b) { int.compare(a.1, b.1) })
  |> result.map(int.to_string)
}

fn top3_product(
  ints: List(Int),
  by compare: fn(#(Int, Int), #(Int, Int)) -> order.Order,
) -> Result(Int, String) {
  count(ints)
  |> dict.to_list()
  |> list.sort(by: compare)
  |> list.take(3)
  |> list.map(pair.first)
  |> list.reduce(int.multiply)
  |> result.replace_error("no ids in input")
}

fn count(items: List(a)) -> dict.Dict(a, Int) {
  list.fold(items, dict.new(), fn(counts, item) {
    let n = dict.get(counts, item) |> result.unwrap(0)
    dict.insert(counts, item, n + 1)
  })
}
