module Website.Landing.Example.Route where

type Request = { method :: String, path :: String }
type Response = { status :: Int, body :: String }

route :: Request -> Response
route { method: "GET", path: "/health" } = { status: 200, body: "OK" }
route _ = { status: 404, body: "Not found" }
