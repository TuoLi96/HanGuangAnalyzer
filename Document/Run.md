# HanGuang - Running Guide

## A. Analysis Procedure

### 1. Set Up the Docker Environment

#### 1.1 Prepare the Working Directory

Create a working directory on the host:

```bash
mkdir workdir
```

#### 1.2 Prepare the Kernel Source Code

Download and extract the Linux kernel source code into `workdir/linux`.

#### 1.3 Pull the Docker Image

Pull the HanGuang Docker image from Docker Hub:

```bash
docker pull tuoli96/hanguang:latest
docker tag tuoli96/hanguang:latest hanguang:latest
```

Alternatively, pull the image from Huawei Cloud:

```bash
docker pull swr.cn-east-3.myhuaweicloud.com/tuoli96/hanguang:latest
docker tag swr.cn-east-3.myhuaweicloud.com/tuoli96/hanguang:latest hanguang:latest
```

#### 1.4 Configure the API Key

Set the DeepSeek API key through an environment variable:

```bash
export DS_API_KEY="your-deepseek-api-key"
```

#### 1.5 Launch the Docker Container

```bash
docker run -it \
    -e HOST_UID="$(id -u)" \
    -e HOST_GID="$(id -g)" \
    -e DS_API_KEY \
    -v "workdir:/workdir" \
    --network host \
    --name hanguang \
    hanguang:latest
```

### 2. Compile the Linux Kernel

Run the following command inside the Docker container:

```bash
./Scripts/compile_linux.sh
```

This script compiles the Linux kernel under `/workdir/linux`, stores the generated intermediate representations (IRs) in `/workdir/Compile`, and saves compilation information in `/workdir/database/Compile/compile.db`.

By default, the script compiles the entire Linux kernel. To compile only a specific kernel module or directory, users can customize `compile_linux.sh` accordingly.

For example, to compile USB drivers, the following command can be used:

```bash
yes "" | make LLVM=1 drivers/usb/ -j"$(nproc)"
```

### 3. Build Kernel-Specific Knowledge

Run the following command to build kernel-specific knowledge:

```bash
./Scripts/build_knowledge.sh
```

All generated knowledge is stored in `/workdir/database/Knowledge`.

### 4. Perform Static Analysis

Run the following command to perform static typestate analysis:

```bash
hg-ts-analysis
```

The detected bug reports are stored in `/workdir/database/Bug/typestate.db`.

Next, convert the static analysis reports into tasks for the LLM-based agent:

```bash
hg-collect-ts-tasks
```

This command converts the detected bug reports into agent verification tasks.

### 5. Perform Agent-Based Verification

Run the following command to start LLM-based bug verification:

```bash
hg-verify-ts
```

The agent analyzes the generated tasks and verifies the reported bugs.

### 6. Review Bug Reports

Start the web-based bug review interface:

```bash
./HTML/BugConfirm/bugconfirm.sh start
```

Open the displayed URL in a web browser to inspect and review the bug reports.

Review labels are stored in:

```text
/workdir/HTML/BugConfirm/data/review-labels.json
```

## B. Quick Start

Users can also execute the main analysis workflow using the provided scripts.

First, run:

```bash
./Scripts/runall_heavy.sh
```

This script performs kernel compilation, kernel-specific knowledge construction, and static typestate analysis (Steps 2–4).

Next, run:

```bash
./Scripts/run_ts_verify.sh
```

This script performs agent-based bug verification (Step 5).

Finally, start the web-based bug review interface:

```bash
./HTML/BugConfirm/bugconfirm.sh start
```

Users can then inspect and review the detected bugs through the web interface.
