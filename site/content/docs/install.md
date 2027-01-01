# Install Ferro UI

Start a project with a tested set of packages.

## Get Ferro

You need Ferro 0.5.2. On a Mac with Apple silicon:

```sh
mkdir -p ~/.local/bin && curl -fsSL https://github.com/Helms-AI/ferro/releases/download/v0.5.2/ferro-v0.5.2-macos-arm64.tar.gz | tar -xz -C ~/.local/bin ferro ferro-pkg && ~/.local/bin/ferro --version
```

On Linux with an Intel or AMD processor:

```sh
mkdir -p ~/.local/bin && curl -fsSL https://github.com/Helms-AI/ferro/releases/download/v0.5.2/ferro-v0.5.2-linux-x86_64.tar.gz | tar -xz -C ~/.local/bin ferro ferro-pkg && ~/.local/bin/ferro --version
```

If your shell can’t find `ferro` later, add `~/.local/bin` to your `PATH`.

## Start a project

This makes a project called `app`, lists the packages and locks their versions:

```sh
ferro new app && cd app && cat > package.ferro <<'EOF' && ferro pkg lock
Package {
    name: "app"
    entry: "app.main"
    caps: [.Stdio, .Env, .Fs, .Process]
    deps: [
        Dep { name: "theme", source: .Git { url: "https://github.com/Helms-AI/ferro-theme.git", tag: "v0.3.1" } }
        Dep { name: "ui.pages", source: .Git { url: "https://github.com/Helms-AI/ferro-ui.git", tag: "v0.7.2", path: "src/ui/pages" } }
        Dep { name: "ui.sys_controls", source: .Git { url: "https://github.com/Helms-AI/ferro-ui.git", tag: "v0.7.2", path: "src/ui/sys_controls" } }
        Dep { name: "ui.renderers", source: .Git { url: "https://github.com/Helms-AI/ferro-ui.git", tag: "v0.7.2", path: "src/ui/renderers" } }
        Dep { name: "ui.real_time", source: .Git { url: "https://github.com/Helms-AI/ferro-ui.git", tag: "v0.7.2", path: "src/ui/real-time" } }
        Dep { name: "ui.docs", source: .Git { url: "https://github.com/Helms-AI/ferro-ui.git", tag: "v0.7.2", path: "src/ui/docs" }, caps: [.Fs, .Process] }
    ]
    grants: [
        Grant { via: ["ui.pages", "ui.core"], source: .Git { url: "https://github.com/Helms-AI/ferro-ui.git", path: "src/ui/core" }, caps: [.Fs, .Process] }
        Grant { via: ["ui.real_time", "ui.genui"], source: .Git { url: "https://github.com/Helms-AI/ferro-ui.git", path: "src/ui/genui" }, caps: [.Env, .Fs, .Process] }
    ]
}
EOF
```

Commit `package.lock`. It records the exact version of every package.

## Why the list is long

Ferro UI is split into packages that need each other. One package on its own doesn’t compile, and `ferro pkg add` can’t add them together, so this list replaces it.

The `grants` lines let two packages that you don’t name yourself use files, processes and environment variables. Ferro refuses to lock without them.

## Add it to a project that you have

Copy the `deps`, `grants` and `caps` into your own `package.ferro`, then run `ferro pkg lock`.

Next, [build your first screen](first-screen).
