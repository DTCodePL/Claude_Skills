---
name: feedback_no_var
description: "Do not use var keyword in C# code - always use explicit types"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 1bfb2307-0971-4570-90fb-be1bf27aabbd
---

Do not use `var` in C# code — always write the explicit type.

**Why:** User preference for explicit typing in this project.

**How to apply:** Any time you write C# code, replace `var` with the concrete type (e.g. `LoginByPinResponse response = ...` instead of `var response = ...`).
