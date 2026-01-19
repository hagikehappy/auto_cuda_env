# --- Restore PATH ---
if [ -n "$CONDA_ORI_PATH" ]; then
    export PATH="$CONDA_ORI_PATH"
    unset CONDA_ORI_PATH
fi

# --- Restore LD_LIBRARY_PATH ---
if [ "$CONDA_ORI_LD_LIBRARY_PATH" = "EMPTY" ]; then
    unset LD_LIBRARY_PATH
    unset CONDA_ORI_LD_LIBRARY_PATH
elif [ -n "$CONDA_ORI_LD_LIBRARY_PATH" ]; then
    export LD_LIBRARY_PATH="$CONDA_ORI_LD_LIBRARY_PATH"
    unset CONDA_ORI_LD_LIBRARY_PATH
fi

# --- Cleanup Environment Variables ---
unset CONDA_CUDA_VERSION
unset CONDA_CUDA_ROOT
unset CONDA_CUDA_PATH
unset CONDA_CUDA_LD_LIBRARY_PATH

echo "CUDA environment deactivated. Original paths restored."
