# Version
CONDA_CUDA_VERSION=12.8
# Path
CONDA_CUDA_ROOT=$HOME/cuda/cuda-$CONDA_CUDA_VERSION
CONDA_CUDA_PATH=$CONDA_CUDA_ROOT/bin
CONDA_CUDA_LD_LIBRARY_PATH=$CONDA_CUDA_ROOT/lib64

# --- Check ---
if [ -d "$CONDA_CUDA_PATH" ] && [ -d "$CONDA_CUDA_LD_LIBRARY_PATH" ]; then
    # Verify if nvcc exists and matches the target version
    if [ -f "$CONDA_CUDA_PATH/nvcc" ]; then
        INSTALLED_VER=$("$CONDA_CUDA_PATH/nvcc" --version | grep "release" | sed 's/.*release \(.*\),.*/\1/')
        if [[ "$INSTALLED_VER" == "$CONDA_CUDA_VERSION"* ]]; then
            echo "Switching CUDA to version $CONDA_CUDA_VERSION at $CONDA_CUDA_ROOT"
        else
            echo "Failed to switch: Version mismatch. Expected $CONDA_CUDA_VERSION, found $INSTALLED_VER at $CONDA_CUDA_ROOT"
            return 1 2>/dev/null || exit 1
        fi
    else
        echo "Failed to switch: nvcc binary not found in $CONDA_CUDA_PATH"
        return 1 2>/dev/null || exit 1
    fi
else
    echo "Failed to switch: CUDA $CONDA_CUDA_VERSION directories not found at $CONDA_CUDA_ROOT"
    return 1 2>/dev/null || exit 1
fi

# --- Backup ---
if [ -z "$CONDA_ORI_PATH" ]; then
    export CONDA_ORI_PATH="$PATH"
fi
if [ -z "$CONDA_ORI_LD_LIBRARY_PATH" ]; then
    export CONDA_ORI_LD_LIBRARY_PATH="${LD_LIBRARY_PATH:-EMPTY}"
fi

# --- Set ---
export PATH="$CONDA_CUDA_PATH:$PATH"
export LD_LIBRARY_PATH="$CONDA_CUDA_LD_LIBRARY_PATH${LD_LIBRARY_PATH:+:${LD_LIBRARY_PATH}}"
