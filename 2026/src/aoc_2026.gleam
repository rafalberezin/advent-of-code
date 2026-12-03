import argv
import gleam/int
import gleam/io
import gleam/list
import gleam/string
import lib/input
import lib/runner
import tty

pub fn main() {
  case tty.is_tty(tty.Stdin) {
    True -> io.println_error("error: expected input on stdin")
    False -> run()
  }
}

fn run() {
  let args = argv.load().arguments

  case parse_args(args) {
    Error(message) -> io.println_error("error: " <> message)

    Ok(#(day, parts)) -> {
      let lines = input.read_stdin_lines([])
      io.println("Advent of Code 2026")

      list.each(parts, fn(part) {
        let #(res, time) = runner.run(day, part, lines)
        io.println(string.repeat("-", 20))

        case res {
          Ok(answer) ->
            io.println(
              "Day "
              <> int.to_string(day)
              <> " Part "
              <> int.to_string(part)
              <> "\nAnswer: "
              <> answer
              <> "\nTime:   "
              <> int.to_string(time),
            )
          Error(err) ->
            io.println_error(
              "Day "
              <> int.to_string(day)
              <> " Part "
              <> int.to_string(part)
              <> "\nError: "
              <> err
              <> "\nTime:   "
              <> int.to_string(time),
            )
        }
      })
    }
  }
}

fn parse_args(args: List(String)) -> Result(#(Int, List(Int)), String) {
  case args {
    [day_arg] ->
      case parse_day(day_arg) {
        Ok(day) -> Ok(#(day, [1, 2]))
        Error(err) -> Error(err)
      }

    [day_arg, part_arg] -> {
      case parse_day(day_arg), parse_part(part_arg) {
        Ok(day), Ok(part) -> Ok(#(day, [part]))
        Error(err), _ -> Error(err)
        _, Error(err) -> Error(err)
      }
    }
    _ -> Error("usage: ./aoc <day> [part]")
  }
}

fn parse_day(day_arg: String) -> Result(Int, String) {
  case int.parse(day_arg) {
    Ok(day) ->
      case day >= 1 && day <= 12 {
        True -> Ok(day)
        False -> Error("day must be between 1 and 12")
      }
    Error(_) -> Error("invalid day: " <> day_arg)
  }
}

fn parse_part(part_arg: String) -> Result(Int, String) {
  case part_arg {
    "1" -> Ok(1)
    "2" -> Ok(2)
    _ -> Error("part must be 1 or 2 (don't specify to run both)")
  }
}
