import Lean.Data.Json

namespace Agent

structure FunctionCall where
  name : String
  arguments : String
  deriving Repr, Inhabited

structure ToolCall where
  id : String
  type : String := "function"
  function : FunctionCall
  deriving Repr, Inhabited

inductive Role where
  | system | user | assistant | tool
  deriving Repr, BEq

structure Message where
  role : Role
  content : Option String := none
  toolCalls : Option (Array ToolCall) := none
  toolCallId : Option String := none
  deriving Repr, Inhabited

structure ProviderConfig where
  baseUrl : String := "http://127.0.0.1:11434/v1"
  apiKey : String := "ollama"
  model : String := "qwen3:8b"
  deriving Repr

end Agent
