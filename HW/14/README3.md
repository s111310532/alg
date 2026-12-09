用Lean 4 寫成的命令列 AI 程式開發助理改造成「本地 Ollama + 多工具並行」

1. 核心架構

Agent/LLM.lean:把對話打包成 JSON，發送給模型 API並解析回覆。

Agent/Tools.lean:內建 4 個本地工具：read（讀檔）、write（寫檔）、list_dir（列目錄）、bash（執行終端機指令），執行前會先問你同不同意。

Agent/Cli.lean:控制「問模型 → 模型要求用工具 → 執行工具 → 把結果丟回給模型」的互動迴圈（支援單次指令與連續對話 REPL）。

2.優點

改成支援本地 Ollama（後，不用網路、不用 API Key、也不用編譯 Rust 就能直接跑。

模型可以一次要求同時讀取 A 和 B，程式會用多執行緒一起執行完再一併回覆，速度更快也更貼近現代 Agent 的架構。

3.運作流程

1.輸入：lake exe agent "幫我檢查 agent/ 目錄下有哪些檔案"

2.Cli.lean 透過 LLM.lean 把問題交給本地的 Ollama 模型。

3.Ollama 判斷需要看目錄，回傳一個 list_dir 的工具請求。

4.Tools.lean 跳出確認提示，你同意後它讀取目錄內容，再交回給 Ollama 整理成自然語言回答你。

使用:https://share.gemini.google/kN7TyAl5U3lt
參考:https://github.com/ccc-lean/leanai/tree/main/agent
