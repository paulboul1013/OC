# OC (One-pass Compiler)

OC 是一個極簡的、面向表達式的程式語言編譯器。它最大的特色在於其 One-pass (單次掃描) 的架構：不構建抽象語法樹 (AST)，在語法分析的同時即時生成目標程式碼。

### 技術特色
- One-pass Architecture: 速度極快，解析與代碼生成同步完成。
- Direct to x86-64: 直接生成 Linux 原生 x86-64 組合語言。
- Stack-based Logic: 使用堆棧機器模型進行運算與變數管理。
- C-lite Syntax: 具備 C 語言的核心語法（變數賦值、算術優先級、多行語句）。

### 建構與執行
確保環境中已安裝 flex, bison 與 gcc。

1. 編譯編譯器本體:
   ```bash
   make
   ```

2. 將 OC 代碼轉為組語:
   ```bash
   ./main > test.s
   ```

3. 連結為執行檔並執行:
   ```bash
   cc test.s -o test
   ./test
   echo $?  # 查看最後表達式的計算結果
   ```

### 範例語法
```c
x = 10;
y = 20;
(x + y) * 2 / 10
// 預期回傳值: 6
```

### 工具鏈
- Frontend: Flex (Lexer), Bison (Parser)
- Backend: x86-64 Assembly
- Language: C

### 參考資料
https://keleshev.com/one-pass-compiler-primer  
https://keleshev.com/abstract-syntax-tree-an-example-in-c/
