import Lean.Data.Json
import Agent.Types

namespace Agent.LLM

open Lean

def roleToString : Role → String
  | .system => "system"
  | .user => "user"
  | .assistant => "assistant"
  | .tool => "tool"

def toolCallToJson (tc : ToolCall) : Json :=
  Json.mkObj [
    ("id", Json.str tc.id),
    ("type", Json.str tc.type),
    ("function", Json.mkObj [
      ("name", Json.str tc.function.name),
      ("arguments", Json.str tc.function.arguments)
    ])
  ]

def messageToJson (msg : Message) : Json :=
  let base := [("role", Json.str (roleToString msg.role))]
  let withContent := match msg.content with
    | some c => base ++ [("content", Json.str c)]
    | none => base ++ [("content", Json.null)]
  let withCalls := match msg.toolCalls with
    | some tcs => withContent ++ [("tool_calls", Json.arr (tcs.map toolCallToJson))]
    | none => withContent
  match msg.toolCallId with
    | some tid => Json.mkObj (withCalls ++ [("tool_call_id", Json.str tid)])
    | none => Json.mkObj withCalls

def parseToolCalls (msgJson : Json) : Array ToolCall :=
  match msgJson.getObjValAs? (Array Json) "tool_calls" with
  | .error _ => #[]
  | .ok arr =>
    arr.filterMap fun item => do
      let id ← item.getObjValAs? String "id" |>.toOption
      let fnObj ← item.getObjVal? "function" |>.toOption
      let name ← fnObj.getObjValAs? String "name" |>.toOption
      -- Ollama 可能回傳 JSON String 或 JSON Object 作為 arguments，統一轉為 String
      let args := match fnObj.getObjValAs? String "arguments" with
        | .ok s => s
        | .error _ => (fnObj.getObjVal? "arguments" |>.toOption |>.map Json.compress).getD "{}"
      pure { id, function := { name, arguments := args } }

/-- 根據 baseUrl 自動分流 HTTP（免 TLS）與 HTTPS -/
def isLocalHttp (url : String) : Bool :=
  url.startsWith "http://"

end Agent.LLM
