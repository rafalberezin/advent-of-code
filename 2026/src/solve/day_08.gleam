import gleam/float
import gleam/int
import gleam/result
import gleam/string

const part2_start_offset = 100_000_000_000_000

pub fn part1(lines: List(String)) -> Result(String, String) {
  use #(seed, start, length) <- result.map(parse_input(lines))
  resolve(seed, start, length)
}

pub fn part2(lines: List(String)) -> Result(String, String) {
  use #(seed, start, length) <- result.map(parse_input(lines))
  resolve(seed, start + part2_start_offset, length)
}

fn resolve(seed: String, start: Int, length: Int) -> String {
  let size = string.byte_size(seed)
  {
    use acc, i <- int.range(0, length, "")
    let i = find_index(i + start - 1, size)
    acc <> string.slice(seed, i, 1)
  }
}

fn find_index(index: Int, size: Int) -> Int {
  case index < size {
    True -> index
    False -> {
      let distance = index - size
      let assert Ok(root) = int.square_root(8 * distance + 1)
      let block = { float.truncate(root) + 1 } / 2
      let offset = distance - block * { block - 1 } / 2
      let index = block * 2 - 2 - offset
      find_index(index, size)
    }
  }
}

fn parse_input(lines: List(String)) -> Result(#(String, Int, Int), String) {
  case lines {
    [
      "Seed: " <> seed,
      "Password start: " <> start,
      "Password length: " <> length,
    ] -> {
      use start <- result.try(
        start
        |> int.parse()
        |> result.replace_error("could not parse start value: " <> start),
      )
      use length <- result.try(
        length
        |> int.parse()
        |> result.replace_error("could not parse length value: " <> length),
      )
      Ok(#(seed, start, length))
    }
    _ -> Error("invalid input")
  }
}
