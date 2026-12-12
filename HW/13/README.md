# 📘 學習筆記：用 AI 與 minilib 參透 Lean 4 數學證明

> **核心悟道**：在 Lean 裡，「寫出數學證明」其實就是「寫出一個能通過編譯器型別檢查（Type Checking）的程式」。

這份筆記記錄了我透過 AI 輔助與精簡版基礎庫（`minilib`），從零理解 Lean 4 形式化證明的學習心得，重點回答兩個最根本的問題：**我到底看懂了 Lean 的什麼？** 以及 **為什麼程式跑完就代表數學定理「證明完畢」？**

---

## 一、 我看懂了 Lean 證明的什麼？

在傳統數學課本裡，證明是一段給「人」看的邏輯論述；但在 Lean 裡，證明是嚴格遵循 **依存型別論（Dependent Type Theory）** 與 **Curry-Howard 同構（Curry-Howard Correspondence）** 的程式碼。

### 1. 命題即型別，證明即程式（Propositions as Types, Proofs as Programs）
這是整個 Lean 宇宙的基石。Lean 並不是靠「理解人類語言的邏輯」來判斷對錯，而是將數學世界與程式世界做了一一對應：

| 數學世界（邏輯命題） | Lean 程式世界（型別系統） | 直白白話文 |
| :--- | :--- | :--- |
| **定理 / 命題 ($P$)** | **型別（Type）** | 函式的規格書或介面（Interface） |
| **證明過程 ($p$)** | **值 / 程式實作（Term）** | 符合該規格書的實體物件或函式 |
| **若 $A$ 則 $B$ ($A \to B$)** | **函式型別 ($A \to B$)** | 吃進一個 $A$ 型別的證據，吐出一個 $B$ 型別的證據 |
| **對所有 $x \in A$，$P(x)$ 成立** | **依存函式型別 ($\forall x : A, P(x)$)** | 吃進任何元素 $x$，就能針對該 $x$ 動態產出對應的證明 |
| **存在 $x \in A$ 使得 $P(x)$ 成立** | **依存序對型別 ($\exists x : A, P(x)$)** | 打包交出兩個東西：一個具體的 $x$，以及 $P(x)$ 成立的證據 |

### 2. 看懂 `theorem` 的真實面貌
當我們在 Lean 寫下一個定理時，其實是在宣告一個函式簽章：

```lean
-- 數學意義：若 P 為真且 Q 為真，則 Q 且 P 也為真
theorem and_swap (P Q : Prop) (h : P ∧ Q) : Q ∧ P := by
  exact ⟨h.right, h.left⟩

```
使用:https://share.gemini.google/WCAtOK1n6UlX
