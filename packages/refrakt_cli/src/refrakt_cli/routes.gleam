//// `refrakt routes` — print the route table from router.gleam.
////

import gleam/io
import gleam/list
import gleam/string
import refrakt_cli/project
import refrakt_cli/status
import simplifile

/// Returns the exit status: `status.failed` when there is no router.
pub fn run() -> Int {
  let app = project.app_name()
  let router_path = "src/" <> app <> "/router.gleam"

  case simplifile.read(router_path) {
    Error(_) -> {
      io.println("Could not read " <> router_path)
      status.failed
    }
    Ok(content) -> {
      let routes = extract_routes(content)
      case routes {
        [] -> io.println("No routes found.")
        _ -> list.each(routes, fn(route) { io.println(route) })
      }
      status.ok
    }
  }
}

/// Extract the route table from the source of a `router.gleam` file, one
/// formatted line (method, path, handler) per route.
pub fn extract_routes(content: String) -> List(String) {
  content
  |> string.split("\n")
  |> list.filter_map(fn(line) {
    let trimmed = string.trim(line)
    case parse_route_line(trimmed) {
      Ok(route) -> Ok(route)
      Error(_) -> Error(Nil)
    }
  })
}

fn parse_route_line(line: String) -> Result(String, Nil) {
  // Match patterns like: [], http.Get -> home_handler.index(req, ctx)
  // or: ["posts"], http.Get -> post_handler.index(req, ctx)
  case string.split_once(line, " -> ") {
    Error(_) -> Error(Nil)
    Ok(#(pattern, handler)) -> {
      case string.contains(pattern, "http.") {
        False -> Error(Nil)
        True -> {
          let method = extract_method(pattern)
          let path = extract_path(pattern)
          let handler_name = extract_handler_name(handler)
          Ok(pad_right(method, 8) <> pad_right(path, 24) <> handler_name)
        }
      }
    }
  }
}

fn extract_method(pattern: String) -> String {
  case string.contains(pattern, "http.Get") {
    True -> "GET"
    False ->
      case string.contains(pattern, "http.Post") {
        True -> "POST"
        False ->
          case string.contains(pattern, "http.Put") {
            True -> "PUT"
            False ->
              case string.contains(pattern, "http.Delete") {
                True -> "DELETE"
                False ->
                  case string.contains(pattern, "http.Patch") {
                    True -> "PATCH"
                    False -> "???"
                  }
              }
          }
      }
  }
}

fn extract_path(pattern: String) -> String {
  // The list pattern is everything up to the first `]`, e.g. `["posts", id`
  // for `["posts", id], http.Get` or just `[` for the root route `[]`.
  let inner = case string.split_once(pattern, "]") {
    Ok(#(list_part, _)) -> list_part |> string.trim |> string.drop_start(1)
    Error(_) -> ""
  }

  case string.trim(inner) {
    "" -> "/"
    inner -> {
      let segments =
        inner
        |> string.split(",")
        |> list.map(fn(segment) {
          let segment = string.trim(segment)
          case segment {
            "\"" <> _ -> string.replace(segment, "\"", "")
            ".." <> rest -> "*" <> rest
            _ -> ":" <> segment
          }
        })
      "/" <> string.join(segments, "/")
    }
  }
}

fn extract_handler_name(handler: String) -> String {
  // Take everything before the first "("
  case string.split_once(handler, "(") {
    Ok(#(name, _)) -> string.trim(name)
    Error(_) -> string.trim(handler)
  }
}

fn pad_right(s: String, width: Int) -> String {
  let padding = width - string.length(s)
  case padding > 0 {
    True -> s <> string.repeat(" ", padding)
    False -> s
  }
}
