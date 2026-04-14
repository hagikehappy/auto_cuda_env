# auto_cuda_env

Automatically switch the CUDA toolchain (`CUDA_HOME` / `PATH` / `LD_LIBRARY_PATH`) when a Python virtual environment is activated, and restore the original system defaults on deactivation.

Three popular environment managers are supported:

- [conda/](conda/)
- [uv/](uv/) (via [direnv](https://direnv.net/))
- [venv/](venv/)

Each directory provides hook snippets that bind the CUDA switch to the environment's activate / deactivate lifecycle, so you never need to `export` paths manually or pollute the global shell.

---

## When to use this

If your machine has multiple CUDA installations (e.g. `/usr/local/cuda-11.8`, `/usr/local/cuda-12.8`, `$HOME/cuda/cuda-12.8`) and different projects need different versions, this repo helps you:

- Switch to the correct CUDA automatically when entering a project's environment;
- Restore the original environment on exit, so temporary variables don't leak into other shells;
- Verify that the target CUDA directory exists and that `nvcc` matches the expected version before switching.

---

## 1. conda

Drop the activate / deactivate scripts into the target conda environment's hook directories:

```
${conda_env}/etc/conda/activate.d/cuda_setup.sh
${conda_env}/etc/conda/deactivate.d/cuda_cleanup.sh
```

Reference implementations:

- [conda/etc/conda/activate.d/cuda_setup.sh](conda/etc/conda/activate.d/cuda_setup.sh)
- [conda/etc/conda/deactivate.d/cuda_cleanup.sh](conda/etc/conda/deactivate.d/cuda_cleanup.sh)

On activation the script will:

1. Verify that `$HOME/cuda/cuda-<CONDA_CUDA_VERSION>` exists and that `nvcc --version` matches the target version prefix;
2. Back up `PATH` / `LD_LIBRARY_PATH` into `CONDA_ORI_*`;
3. Prepend the target CUDA's `bin` / `lib64` to the corresponding environment variables.

Adjust `CONDA_CUDA_VERSION` and `CONDA_CUDA_ROOT` at the top of [cuda_setup.sh](conda/etc/conda/activate.d/cuda_setup.sh) to match your layout.

## 2. uv (direnv)

uv does not provide its own activate hooks, so [direnv](https://direnv.net/) is used to load the environment automatically when you `cd` into the project:

```bash
sudo apt install direnv
# Add to ~/.bashrc:
eval "$(direnv hook bash)"

# Place .envrc at the project root, then:
direnv allow
```

See [.envrc](uv/.envrc):

- Automatically `source .venv/bin/activate`;
- After verifying that `TARGET_CUDA_PATH` exists, export `CUDA_HOME` and append `bin` / `lib64` to the corresponding paths.

Change `TARGET_CUDA_PATH` to match your installation.

## 3. venv

`venv` has no `activate.d` mechanism, so the snippets must be inlined into `${venv}/bin/activate`:

- Append the contents of [venv/activate](venv/activate) to the end of the `activate` script;
- Insert the contents of [venv/deactivate](venv/deactivate) at the beginning of the `deactivate()` function inside `activate`.

Behavior:

- On activation, back up `CUDA_HOME` / `PATH` / `LD_LIBRARY_PATH` into `_OLD_CUSTOM_*` and prepend the target CUDA paths;
- On `deactivate`, restore from the backups; if `CUDA_HOME` / `LD_LIBRARY_PATH` were not set originally, `unset` them.

Set `CUSTOM_CUDA_PATH` to the desired CUDA installation directory.

---

## Design notes

- **Idempotent restore**: every variant backs up the original `PATH` / `LD_LIBRARY_PATH` / `CUDA_HOME` first and restores them strictly on exit, so repeated enter/exit cycles never accumulate stale path entries.
- **Prepend, don't append**: the target CUDA's `bin` / `lib64` are placed at the front of `PATH` / `LD_LIBRARY_PATH` to override the system default CUDA.
- **Existence checks**: before switching, the target directory and `nvcc` are validated; mismatches fail loudly instead of silently using the wrong CUDA.
