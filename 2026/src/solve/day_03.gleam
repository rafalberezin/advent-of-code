import gleam/int
import gleam/list
import gleam/set.{type Set}
import lib/input
import lib/range

type Point =
  #(Int, Int)

type TreeGrid =
  Set(Point)

// "#"
const tree_byte = 35

pub fn part1(lines: List(String)) -> Result(String, String) {
  let #(grid, size) = parse_input(lines)

  // slow :(
  range.ascending(0, size.0 - 1)
  |> list.combination_pairs()
  |> list.map(fn(rows) {
    let row_dist = rows.1 - rows.0

    range.ascending(0, size.1 - 1)
    |> list.combination_pairs()
    |> list.filter(fn(cols) { row_dist == cols.1 - cols.0 })
    |> list.count(fn(cols) {
      [
        #(rows.0, cols.0),
        #(rows.0, cols.1),
        #(rows.1, cols.0),
        #(rows.1, cols.1),
      ]
      |> list.all(fn(point) { set.contains(grid, point) })
    })
  })
  |> int.sum()
  |> int.to_string()
  |> Ok
}

pub fn part2(lines: List(String)) -> Result(String, String) {
  let #(grid, size) = parse_input(lines)
  let trees = set.to_list(grid)

  list_product(trees, trees)
  |> list.count(fn(pair) {
    let #(a, b) = pair
    b.0 > a.0 && b.1 >= a.1 && is_square(grid, size, a, b)
  })
  |> int.to_string()
  |> Ok
}

// assumes:
// a and b are trees
// b >/>= a
fn is_square(grid: TreeGrid, size: Point, a: Point, b: Point) -> Bool {
  let i = b.0 - a.0
  let j = b.1 - a.1

  let c = #(a.0 + j, a.1 - i)
  let d = #(b.0 + j, b.1 - i)

  c.0 >= 0
  && c.0 < size.0
  && c.1 >= 0
  && c.1 < size.1
  && d.0 >= 0
  && d.0 < size.0
  && d.1 >= 0
  && d.1 < size.1
  && set.contains(grid, #(a.0 + j, a.1 - i))
  && set.contains(grid, #(b.0 + j, b.1 - i))
}

fn list_product(a: List(a), b: List(b)) -> List(#(a, b)) {
  use first <- list.flat_map(a)
  use second <- list.map(b)
  #(first, second)
}

fn parse_input(lines: List(String)) -> #(TreeGrid, Point) {
  input.char_grid(lines) |> parse_grid(0, #(set.new(), 0))
}

fn parse_grid(
  grid: List(BitArray),
  row_i: Int,
  acc: #(TreeGrid, Int),
) -> #(TreeGrid, Point) {
  case grid {
    [row, ..rest] ->
      parse_row(row, row_i, 0, acc)
      |> parse_grid(rest, row_i + 1, _)
    [] -> #(acc.0, #(row_i, acc.1))
  }
}

fn parse_row(
  bits: BitArray,
  row_i: Int,
  col_i: Int,
  acc: #(TreeGrid, Int),
) -> #(TreeGrid, Int) {
  case bits {
    <<byte, rest:bytes>> -> {
      parse_row(rest, row_i, col_i + 1, case byte == tree_byte {
        True -> #(set.insert(acc.0, #(row_i, col_i)), 0)
        False -> acc
      })
    }
    _ -> #(acc.0, col_i)
  }
}
