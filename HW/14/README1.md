用 Lean 寫 lambda表達式

利用淺層輸入

使用這三個指令來與 Lean 互動（將游標移至該行即可在右側看到輸出）：

#check <表達式>：檢查這個 Lambda 表達式的型別是什麼（例如 #check cTrue 會顯示 ChurchBool）。

#eval <表達式>：使用虛擬機快速執行並算出具體值（適合看最終數字或布林結果）。

#reduce <表達式>：使用核心邏輯引擎進行純粹的 𝛽 β-歸約化簡（適合看函數展開後的結構，如 #reduce cNot cTrue 會直接把結果化簡成 fun α t f => f，證明它完全等價於 cFalse）

使用:https://share.gemini.google/rliElpjCcDZ6
