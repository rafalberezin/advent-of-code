import gleam/bool
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/set.{type Set}
import gleam/string
import lib/vec2

type Graph =
  Dict(Int, Set(Int))

const connection_sep = "-"

const id_sep = ","

const anchor_points = #(#(1, #(47, 30)), #(2, #(29, 59)), #(3, #(56, 35)))

const example_anchor_points = #(
  #(1, #(11, 20)),
  #(2, #(10, 22)),
  #(3, #(12, 20)),
)

const target_point = 2026

const example_target_point = 7

// some small value to use example date for grids smaller grids
const example_size_cap = 50

pub fn part1(lines: List(String)) -> Result(String, String) {
  use graph <- result.try(parse_input(lines))

  graph
  |> center()
  |> result.map(int.to_string)
}

pub fn part2(lines: List(String)) -> Result(String, String) {
  use graph <- result.try(parse_input(lines))

  let is_example = dict.size(graph) < example_size_cap

  // globals
  let #(#(a, a_pos_g), #(b, b_pos_g), #(c, c_pos_g)) = case is_example {
    True -> example_anchor_points
    False -> anchor_points
  }

  let t = case is_example {
    True -> example_target_point
    False -> target_point
  }

  use #(a_pos, b_pos, c_pos, t_pos) <- result.try(
    graph
    |> get_local_anchors(a, b, c, t),
  )

  let ab = vec2.sub(b_pos, a_pos)
  let ac = vec2.sub(c_pos, a_pos)
  let at = vec2.sub(t_pos, a_pos)

  let ab_g = vec2.sub(b_pos_g, a_pos_g)
  let ac_g = vec2.sub(c_pos_g, a_pos_g)

  let d = vec2.det(ab, ac)
  use <- bool.guard(d == 0, Error("anchors are colinear"))

  let ab_d = vec2.det(at, ac)
  let ac_d = vec2.det(ab, at)

  let ab_gd = vec2.mul_scalar(ab_g, ab_d)
  let ac_gd = vec2.mul_scalar(ac_g, ac_d)

  let t_pos_g =
    ab_gd
    |> vec2.add(ac_gd)
    |> vec2.div_scalar(d)
    |> vec2.add(a_pos_g)

  Ok(int.to_string(t_pos_g.0) <> "," <> int.to_string(t_pos_g.1))
}

fn center(graph: Graph) -> Result(Int, String) {
  let corners = find_corners(graph)

  let last = center_next_layer(graph, corners, corners)
  case last |> set.to_list() {
    [id] -> Ok(id)
    _ -> Error("Could not find center")
  }
}

// assumes exactly one middle point
fn center_next_layer(
  graph: Graph,
  current: Set(Int),
  seen: Set(Int),
) -> Set(Int) {
  let next = {
    use next, id <- set.fold(current, set.new())
    let neighbours = dict.get(graph, id) |> result.lazy_unwrap(set.new)

    use next, neighbour <- set.fold(neighbours, next)
    case set.contains(seen, neighbour) {
      True -> next
      False -> {
        set.insert(next, neighbour)
      }
    }
  }

  case set.size(next) {
    0 -> current
    _ -> center_next_layer(graph, next, set.union(next, seen))
  }
}

fn find_corners(graph: Graph) -> Set(Int) {
  use acc, id, neighbours <- dict.fold(graph, set.new())
  case set.size(neighbours) == 2 {
    True -> set.insert(acc, id)
    False -> acc
  }
}

fn get_local_anchors(graph: Graph, a: Int, b: Int, c: Int, t: Int) {
  let corners = find_corners(graph) |> set.to_list()

  use #(corner, other_corners) <- result.try(case corners {
    [first, ..rest] -> Ok(#(first, rest))
    _ -> Error("could not find corners")
  })

  let corner_distances = distance(graph, corner)

  let adjacent_corner_data =
    other_corners
    |> list.filter_map(fn(corner) {
      let dist = dict.get(corner_distances, corner)
      use dist <- result.map(dist)
      #(corner, dist)
    })
    |> list.sort(fn(x, y) { int.compare(x.1, y.1) })
    |> list.first()
    |> result.replace_error("could not find second corner")

  use #(adjacent_corner, max_col) <- result.try(adjacent_corner_data)
  let adjacent_corner_distances = distance(graph, adjacent_corner)

  let local_pos = find_pos(
    _,
    corner_distances,
    adjacent_corner_distances,
    max_col,
  )

  {
    use a_pos <- result.try(local_pos(a))
    use b_pos <- result.try(local_pos(b))
    use c_pos <- result.try(local_pos(c))
    use t_pos <- result.map(local_pos(t))
    #(a_pos, b_pos, c_pos, t_pos)
  }
  |> result.replace_error("could not find anchor points")
}

fn distance(graph: Graph, target: Int) -> Dict(Int, Int) {
  distance_loop(
    graph,
    set.from_list([target]),
    dict.from_list([#(target, 0)]),
    1,
  )
}

fn distance_loop(
  graph: Graph,
  current: Set(Int),
  map: Dict(Int, Int),
  dist: Int,
) -> Dict(Int, Int) {
  let next = {
    use next, id <- set.fold(current, set.new())
    let neighbours = dict.get(graph, id) |> result.lazy_unwrap(set.new)

    use next, neighbour <- set.fold(neighbours, next)
    case dict.has_key(map, neighbour) {
      True -> next
      False -> {
        set.insert(next, neighbour)
      }
    }
  }

  case set.size(next) {
    0 -> map
    _ ->
      distance_loop(
        graph,
        next,
        set.fold(next, map, fn(map, id) { dict.insert(map, id, dist) }),
        dist + 1,
      )
  }
}

fn find_pos(
  id: Int,
  corner_distance: Dict(Int, Int),
  adjacent_corner_distance: Dict(Int, Int),
  max_col: Int,
) -> Result(#(Int, Int), Nil) {
  use a_dist <- result.try(dict.get(corner_distance, id))
  use b_dist <- result.map(dict.get(adjacent_corner_distance, id))

  let col = { a_dist - b_dist + max_col } / 2
  let row = a_dist - col
  #(row, col)
}

fn parse_input(lines: List(String)) -> Result(Graph, String) {
  {
    use acc, line <- list.try_fold(lines, dict.new())

    use #(from, targets) <- result.try(
      line
      |> string.split_once(connection_sep),
    )

    use from <- result.try(int.parse(from))

    use targets <- result.map(
      targets
      |> string.split(id_sep)
      |> list.try_map(int.parse),
    )

    use acc, target <- list.fold(targets, acc)

    acc
    |> dict.upsert(from, upsert_target(_, target))
    |> dict.upsert(target, upsert_target(_, from))
  }
  |> result.replace_error("could not parse input")
}

fn upsert_target(targets: Option(Set(Int)), target: Int) -> Set(Int) {
  case targets {
    Some(targets) -> set.insert(targets, target)
    None -> set.from_list([target])
  }
}
