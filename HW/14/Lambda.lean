-- ==========================================
-- 步驟 1：基本函數定義與套用 (Application)
-- ==========================================
-- 定義一個簡單的加一函數：λx. x + 1
def addOne : Nat → Nat := fun x => x + 1

-- #eval 會直接執行並印出最終數值結果
#eval addOne 5   -- Infoview 顯示: 6

-- ==========================================
-- 步驟 2：多參數函數與柯里化 (Currying)
-- ==========================================
-- 在 Lambda 演算中，多參數函數本質上是「回傳函數的函數」：λx. λy. x + y
def add : Nat → Nat → Nat := fun x => fun y => x + y

-- 部份套用（Partial Application）：只給第一個參數 10，會得到一個「把輸入加 10」的新函數
def addTen : Nat → Nat := add 10

#eval addTen 7   -- Infoview 顯示: 17

-- ==========================================
-- 步驟 3：邱奇布林值 (Church Booleans)
-- ==========================================
-- 定義布林型別：接收兩個同型別 α 的選項，回傳其中一個
def ChurchBool := (α : Type) → α → α → α

-- True 選擇第一個參數 (λt. λf. t)
def cTrue : ChurchBool := fun _ t _ => t

-- False 選擇第二個參數 (λt. λf. f)
def cFalse : ChurchBool := fun _ _ f => f

-- 定義 Not 邏輯閘：如果是 True 就選 False，反之選 True
def cNot (b : ChurchBool) : ChurchBool :=
  fun α t f => b α f t

-- 輔助函數：把 ChurchBool 轉成 Lean 內建的 Bool 方便觀察結果
def toBool (b : ChurchBool) : Bool :=
  b Bool true false

#eval toBool cTrue          -- Infoview 顯示: true
#eval toBool (cNot cTrue)   -- Infoview 顯示: false

-- ==========================================
-- 步驟 4：觀察歸約過程 (#reduce vs #eval)
-- ==========================================
-- #reduce 會強制 Lean 展開所有 Lambda 定義進行符號化簡（β-歸約）
#reduce (fun x => x + 2) 3   -- Infoview 顯示: 5
#reduce cNot cTrue           -- Infoview 顯示展開後的匿名函數: fun α t f => f
