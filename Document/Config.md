# HanGuang - Config

This document describes how to configure HanGuang. All configuration files are located in `HanGuang/Config` and can be modified accordingly.

## A. Chat Configuration (`chat.config`)

The `chat.config` file specifies the LLM provider, model, and API pricing information used by HanGuang.

### 1. Configuration Structure

The following is an example configuration for DeepSeek:

```json
{
    "provider": "DeepSeek",
    "model": "deepseek-v4-flash",
    "DeepSeek": {
        "deepseek-v4-flash": {
            "in_cost": 1,
            "cached_in_cost": 0.02,
            "out_cost": 4
        }
    }
}
```

### 2. Configuration Fields

| Field | Description |
|---|---|
| `provider` | Specifies the LLM provider used by HanGuang. |
| `model` | Specifies the model used for LLM-based bug verification. |
| `DeepSeek` | Contains the model-specific configurations for the DeepSeek provider. |
| `in_cost` | Cost per million input tokens. |
| `cached_in_cost` | Cost per million cached input tokens. |
| `out_cost` | Cost per million output tokens. |

The cost fields are used to estimate the API usage cost during analysis.

### 3. Configuring the LLM Provider and Model

Users can select the LLM provider and model by modifying the `provider` and `model` fields.

For example:

```json
{
    "provider": "DeepSeek",
    "model": "deepseek-v4-flash"
}
```

The selected model must have a corresponding configuration under the specified provider, including its API pricing information.

### 4. Supporting Other LLM Providers

HanGuang currently mainly supports DeepSeek. Support for additional LLM providers can be added by implementing the corresponding LLM interface under:

```text
HanGuang/Source/python/Agent/lib/Base/Chat/
```

After implementing the corresponding provider support, users can extend `chat.config` with the provider name, model name, and model-specific configuration.

## B. Agent Configuration (`agent.config`)

The `agent.config` file specifies the runtime configuration of the LLM-based agent.

### 1. Configuration Structure

The following is an example configuration:

```json
{
    "threads": 8,
    "max_tool_rounds": 100,
    "batch_size": 100
}
```

### 2. Configuration Fields

| Field | Description |
|---|---|
| `threads` | Specifies the number of threads used to execute tasks concurrently in a single run. |
| `max_tool_rounds` | Specifies the maximum number of tool invocation rounds allowed for a single task. |
| `batch_size` | Specifies the number of tasks grouped into a single batch for processing. |

Users can adjust these parameters according to their computational resources and workload.

## C. Compile Configuration (`compile.config`)

The `compile.config` file contains configuration options related to kernel compilation. HanGuang provides the default compilation environment and configuration through its Docker image, so users generally do not need to modify this file.

Modifications may be required only when using a customized compilation.