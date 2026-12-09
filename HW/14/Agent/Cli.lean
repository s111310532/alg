import Agent.Types
import Agent.LLM

namespace Agent.Loop

/-- 單一工具執行器介面（對應 Agent/Tools.lean） -/
abbrev ToolExecutor := String → String → IO String

/-- 並行執行多個 ToolCall 並維持與原始順序一致的 tool 回應訊息 -/
def executeToolsParallel (exec : ToolExecutor) (calls : Array ToolCall) : IO (Array Message) := do
  -- 為每個 tool_call 建立非同步 IO Task
  let tasks ← calls.mapM fun tc => do
    IO.asTask (prio := .dedicated) do
      let output ← exec tc.function.name tc.function.arguments
      pure ({
        role := .tool
        content := some output
        toolCallId := some tc.id
      } : Message)
  -- 等待所有 Task 完成並解包結果
  tasks.mapM fun task => do
    match ← IO.wait task with
    | .ok msg => pure msg
    | .error err => pure {
        role := .tool
        content := some s!"Tool execution failed: {err.toString}"
        toolCallId := some "error"
      }

/-- 完整的 Multi-turn Agent Loop -/
partial def runAgentLoop
    (cfg : ProviderConfig)
    (callChatApi : ProviderConfig → Array Message → IO Message)
    (execTool : ToolExecutor)
    (history : Array Message) : IO (Array Message) := do
  let assistantMsg ← callChatApi cfg history
  let nextHistory := history.push assistantMsg
  match assistantMsg.toolCalls with
  | none => pure nextHistory
  | some calls =>
    if calls.isEmpty then
      pure nextHistory
    else
      IO.println s!"[Agent] 並行執行 {calls.size} 個工具..."
      let toolResults ← executeToolsParallel execTool calls
      runAgentLoop cfg callChatApi execTool (nextHistory ++ toolResults)

end Agent.Loop
