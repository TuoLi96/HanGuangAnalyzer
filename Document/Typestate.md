# HanGuang - Typestate

HanGuang performs static typestate analysis to detect various types of bugs in the Linux kernel. Each typestate is defined as a finite-state machine (FSM) in JSON format. The JSON files are located in `Metadata/Analyzer/BugDetection/TSes` and can be enabled or disabled through `ts.json` in the same directory.

The detected bugs are recorded in `workdir/database/Bug/typestate.db`, together with their corresponding typestate names.

## A. Customized Typestate Design Guide

HanGuang allows users to define customized finite-state machines (FSMs) in JSON format to detect various types of bugs in the Linux kernel. Users can specify states, actions, state transitions, propagation rules, bug descriptions, and other analysis configurations without modifying the underlying analysis engine.

### 1. Overview

A typestate consists of the following components:

| Component | Description |
|---|---|
| `state` | Defines the states used by the FSM. |
| `action` | Defines the program operations that trigger state transitions. |
| `transition` | Specifies how actions change the current state. |
| `propagate` | Defines how states propagate from a structure to its fields. For example, when a pointer `p` to a structure is allocated using `kmalloc()`, `p` is in the `HeapRef` state, while its fields (e.g., `p->f`) are in the `Uninit` state. Thus, the propagation rule is `HeapRef` → `Uninit`. |
| `bug` | Describes the detected bug, including its name, description, and bug state. |
| `sliced_action` | Specifies the actions used as criteria for program slicing. The slicing process retains the relevant code between these actions to improve analysis efficiency. |
| `context` | Optionally defines the starting and ending actions for extracting function call paths. The extracted context is retained in the bug report. |
| `merge` | Defines how states are merged at the join points of different control-flow paths during data-flow analysis. |

The following sections explain each component in detail.

### 2. JSON Structure

A typestate is defined using a JSON object with the following structure:

```json
{
    "state": [],
    "action": {},
    "transition": [],
    "propagate": [],
    "bug": {},
    "sliced_action": [],
    "context": {},
    "merge": []
}
```

Each component is described below.

### 3. Defining States

The `state` field declares all states used by the FSM.

For example:

```json
"state": ["Init", "HeapRef", "Uninit", "HUBI"]
```

Each state represents an abstract condition of a program variable or memory object during analysis.

For example, a heap use-before-initialization detector may define the following states:

- `HeapRef`: The variable refers to dynamically allocated memory.
- `Uninit`: The referenced memory has not been initialized.
- `Init`: The memory has been initialized.
- `HUBI`: An access to uninitialized heap memory has been detected.

HanGuang also supports the special state `Any` in transition definitions, which matches any current state. `Any` does not need to be declared in the `state` field.

### 4. Defining Actions

The `action` field declares the program operations recognized by the FSM. Each action is associated with a list of API names, API specifications, or an empty list for built-in actions.

For example:

```json
"action": {
    "Ret_Alloca": [
        "malloc",
        "kmalloc",
        "kmalloc_array",
        "vmalloc"
    ],
    "CallInit": [],
    "Access": [],
    "Store": []
}
```

There are two categories of actions.

#### 4.1 API-Based Actions

An API-based action is associated with a list of API names or API specifications.

There are two naming conventions:

- **`Ret_`**: Represents an action associated with the return value of an API call.
- **`Call_`**: Represents an action associated with invoking an API.

The remaining part of the action name describes the operation relevant to bug detection.

For example:

```json
"Ret_Alloca": [
    "malloc",
    "kmalloc",
    "kzalloc",
    "vmalloc"
]
```

This definition associates the `Ret_Alloca` action with the specified memory allocation APIs.

Some API-based actions support additional attributes. For example, a memory deallocation action can specify which function argument represents the memory object being freed:

```json
"Call_Free": [
    {
        "func_name": "free",
        "arg_idx": 0
    },
    {
        "func_name": "kmem_cache_free",
        "arg_idx": 1
    },
    {
        "func_name": "kfree",
        "arg_idx": 0
    }
]
```

Here, `func_name` specifies the API name, while `arg_idx` specifies the zero-based index of the argument representing the target memory object.

#### 4.2 Built-in Actions

Built-in actions are recognized directly by HanGuang rather than being associated with specific API names.

For example:

```json
"CallInit": [],
"Access": [],
"Store": [],
"BrNonNull": [],
"Ref": []
```

These actions represent operations such as initialization, memory access, memory stores, conditional branches, and pointer dereferences.

An empty list indicates that the action does not require an explicit API list.

Users can combine API-based and built-in actions to describe more complex bug patterns.

### 5. Defining State Transitions

The `transition` field defines how the FSM changes its state when an action occurs.

Each transition contains three fields:

| Field | Description |
|---|---|
| `curr_state` | The current state required to trigger the transition. |
| `act` | The action that triggers the transition. |
| `next_state` | The state assigned after the transition. |

For example:

```json
"transition": [
    {
        "curr_state": "Any",
        "act": "Ret_Alloca",
        "next_state": "HeapRef"
    },
    {
        "curr_state": "Uninit",
        "act": "Access",
        "next_state": "HUBI"
    }
]
```

The first transition indicates that a memory allocation operation changes the corresponding variable's state to `HeapRef`, regardless of its previous state.

The second transition indicates that accessing memory in the `Uninit` state triggers the `HUBI` bug state.

The special state `Any` matches any current state and is useful when an action should trigger a transition regardless of the previous state.

Multiple transitions can be defined for the same action to describe different program behaviors.

### 6. Defining State Propagation

The `propagate` field specifies how states propagate from a structure to its fields.

Each propagation rule contains two fields:

| Field | Description |
|---|---|
| `parent_state` | The state of the parent structure. |
| `child_state` | The state propagated to its fields. |

For example:

```json
"propagate": [
    {
        "parent_state": "Uninit",
        "child_state": "Uninit"
    },
    {
        "parent_state": "HeapRef",
        "child_state": "Uninit"
    }
]
```

These rules describe how states propagate from a structure to its fields.

For example, when a pointer `p` to a structure is allocated using `kmalloc()`, `p` is in the `HeapRef` state, while its fields (e.g., `p->f`) are in the `Uninit` state. Thus, the propagation rule is `HeapRef` → `Uninit`.

### 7. Defining Bug Information

The `bug` field describes the target bug pattern and provides the information required for bug reporting and LLM-based verification.

It contains the following fields:

| Field | Description |
|---|---|
| `name` | A human-readable bug name. |
| `tbl` | The database table identifier used to store the reports. |
| `bug_desp` | A description of the target bug pattern, which is included in the task prompt provided to the LLM agent. |
| `key_actions` | The key actions involved in the bug pattern. |
| `bug_state` | The FSM state indicating that the bug has been detected. |

For example:

```json
"bug": {
    "name": "Heap Use Before Initialization",
    "tbl": "hubi",
    "bug_desp": "This bug is caused by reading heap memory before it is initialized.",
    "key_actions": [
        {
            "action": "Ret_Alloca",
            "act_desp": "Allocate a heap memory object"
        },
        {
            "action": "Access",
            "act_desp": "Access [OBJ]"
        }
    ],
    "bug_state": "HUBI"
}
```

#### 7.1 Key Actions

The `key_actions` field describes the essential operations involved in the target bug pattern.

Each key action contains:

- `action`: The corresponding action name defined in the `action` field.
- `act_desp`: A human-readable description of the action. This description is included in the task prompt provided to the LLM agent to guide bug verification.

The special placeholder `[OBJ]` can be used to represent the relevant program object in action descriptions. When generating the static analysis report, HanGuang automatically replaces `[OBJ]` with the corresponding object name in the source code.

If `[OBJ]` is specified in `act_desp` but the static analyzer cannot resolve the corresponding object name, the report will be discarded before being passed to the LLM agent for further analysis.

For example:

```json
{
    "action": "Ref",
    "act_desp": "Dereference [OBJ]"
}
```

#### 7.2 Bug State

The `bug_state` field identifies the state in which the FSM reports a bug.

For example:

```json
"bug_state": "NPD"
```

When the FSM reaches this state, HanGuang generates a corresponding bug report.

### 8. Configuring Program Slicing

The `sliced_action` field specifies the actions used as criteria for program slicing.

For example:

```json
"sliced_action": [
    "Ret_Alloca",
    "CallInit",
    "Store",
    "Access"
]
```

HanGuang performs program slicing based on the specified actions, retaining the relevant code between them, including the instructions associated with these actions.

This configuration preserves the relevant code needed to reason about the target bug while excluding irrelevant code, thereby improving analysis efficiency.

The actions specified in this field should be consistent with those defined in the `action` field.

### 9. Configuring Analysis Context

The optional `context` field specifies the starting and ending actions used to extract the analysis context.

For example:

```json
"context": {
    "start_action": "Ret_Alloca",
    "end_action": "Access"
}
```

In this example, HanGuang extracts all function call paths from the memory allocation operation (`Ret_Alloca`) to the memory access operation (`Access`).

The extracted context is retained in the bug report and subsequently provided to the LLM agent for bug verification.

Both actions should be defined in the corresponding `action` field.

### 10. Defining State Merging

The `merge` field specifies how states are merged at the join points of different control-flow paths during data-flow analysis.

Each merge rule contains three fields:

| Field | Description |
|---|---|
| `state1` | The first state involved in the merge. |
| `state2` | The second state involved in the merge. |
| `merged_state` | The resulting state after merging. |

For example:

```json
"merge": [
    {
        "state1": "Any",
        "state2": "Uninit",
        "merged_state": "Uninit"
    },
    {
        "state1": "Init",
        "state2": "Init",
        "merged_state": "Init"
    }
]
```

These rules specify that merging `Any` and `Uninit` results in `Uninit`, while merging two `Init` states preserves the `Init` state.

Users should define appropriate merge rules according to the semantics of their target bug pattern.

### 11. Enabling a Typestate

A typestate can be enabled by setting its `enable` field to `true` in `ts.json`.

Users can also configure the scope of static analysis through the `scope` field:
- `inter`: Performs inter-procedural analysis.
- `intra`: Performs intra-procedural analysis.

This allows users to choose between inter-procedural and intra-procedural analysis for each typestate.

## B. Currently Supported Bug Types

### Null Pointer Dereference (NPD)

- **`indirect_npd`**: Detects potential null pointer dereferences caused by accessing a pointer on a branch where a conditional statement establishes that the pointer is `NULL`.
- **`ret_npd`**: Detects potential null pointer dereferences caused by accessing a pointer returned by an API that may return `NULL` without an appropriate null check.

### Use-Before-Initialization (UBI)

- **`heap_ubi`**: Detects accesses to dynamically allocated memory that has not been initialized.
- **`stack_ubi`**: Detects accesses to stack variables that have not been initialized.

### Use-After-Free (UAF)

- **`uaf`**: Detects accesses to memory that has already been freed.