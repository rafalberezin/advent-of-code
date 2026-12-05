import gleam/bool
import gleam/int
import gleam/list
import gleam/result
import gleam/set.{type Set}
import gleam/string

// idc about div by 0
// apparently no negatives?

const start_val = 0

const button_sep = " "

const button_open = "["

const button_close = "]"

const button_replace_sep = "->"

const part2_limit = 9999

type Button {
  Append(n: Int)
  Multiply(n: Int)
  Divide(n: Int)
  Replace(from: Int, to: Int)
  Oct
  Bksp
}

pub fn part1(lines: List(String)) -> Result(String, String) {
  use buttons <- result.try(parse_input(lines))

  set.new()
  |> set.insert(start_val)
  // hmm
  |> expand(set.new(), _, buttons)
  |> expand(set.new(), _, buttons)
  |> expand(set.new(), _, buttons)
  |> set.to_list()
  |> int.sum()
  |> int.to_string()
  |> Ok
}

pub fn part2(lines: List(String)) -> Result(String, String) {
  use buttons <- result.try(parse_input(lines))

  set.new()
  |> set.insert(start_val)
  |> next_press(set.new(), _, buttons)
  |> set.to_list()
  |> int.sum()
  |> int.to_string()
  |> Ok
}

fn next_press(
  seen: Set(Int),
  next: Set(Int),
  buttons: List(Button),
) -> Set(Int) {
  let next = expand(seen, next, buttons)
  case set.size(next) == 0 {
    True -> seen
    False -> seen |> set.union(next) |> next_press(next, buttons)
  }
}

fn expand(seen: Set(Int), next: Set(Int), buttons: List(Button)) -> Set(Int) {
  use next, val <- set.fold(next, set.new())
  use next, button <- list.fold(buttons, next)
  let val = press(val, button)
  case val > part2_limit || set.contains(seen, val) {
    True -> next
    False -> set.insert(next, val)
  }
}

fn press(val: Int, button: Button) -> Int {
  case button {
    Append(n) -> append(val, n)
    Multiply(n) -> multiply(val, n)
    Divide(n) -> divide(val, n)
    Replace(from, to) -> replace(val, from, to)
    Oct -> oct(val)
    Bksp -> bksp(val)
  }
}

fn append(val: Int, button: Int) -> Int {
  val * 10 + button
}

fn multiply(val: Int, button: Int) -> Int {
  val * button
}

fn divide(val: Int, button: Int) -> Int {
  val / button
}

fn replace(val: Int, from: Int, to: Int) -> Int {
  case val == 0 && from == 0 {
    True -> to
    False -> replace_loop(val, from, to, 1, 0)
  }
}

fn replace_loop(val: Int, from: Int, to: Int, place: Int, acc: Int) -> Int {
  case val == 0 {
    True -> acc
    False -> {
      let digit = val % 10
      let digit = case digit == from {
        True -> to
        False -> digit
      }
      replace_loop(val / 10, from, to, place * 10, acc + digit * place)
    }
  }
}

fn oct(val: Int) {
  to_base_loop(val, 8, 1, 0)
}

fn to_base_loop(val: Int, base: Int, place: Int, acc: Int) -> Int {
  case val == 0 {
    True -> acc
    False ->
      to_base_loop(val / base, base, place * 10, acc + { val % base } * place)
  }
}

fn bksp(val: Int) {
  divide(val, 10)
}

fn parse_input(lines: List(String)) -> Result(List(Button), String) {
  let line =
    lines
    |> list.first()
    |> result.replace_error("no input data")

  use line <- result.try(line)
  line
  |> string.split(button_sep)
  |> list.try_map(parse_button)
  |> result.replace_error("incorrect input format")
}

fn parse_button(button: String) -> Result(Button, Nil) {
  use <- bool.guard(
    !string.starts_with(button, button_open)
      || !string.ends_with(button, button_close),
    Error(Nil),
  )

  let button =
    button
    |> string.remove_prefix(button_open)
    |> string.remove_suffix(button_close)

  case button {
    "*" <> n -> n |> int.parse() |> result.map(Multiply)
    "/" <> n -> n |> int.parse() |> result.map(Divide)
    "oct" -> Ok(Oct)
    "bksp" -> Ok(Bksp)
    _ -> {
      // replace
      case string.split_once(button, button_replace_sep) {
        Ok(#(from, to)) -> {
          case int.parse(from), int.parse(to) {
            Ok(from), Ok(to) -> Ok(Replace(from, to))
            _, _ -> Error(Nil)
          }
        }
        // append
        Error(_) -> {
          case int.parse(button) {
            Ok(val) -> Ok(Append(val))
            _ -> Error(Nil)
          }
        }
      }
    }
  }
}
