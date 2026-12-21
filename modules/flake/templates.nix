_:

{
  flake.templates = {
    bun = {
      description = "TypeScript Bun service with Bun test and a Nix dev shell";
      path = ../../templates/bun;
    };
    local-services = {
      description = "Docker Compose recipes for PostgreSQL, Redis, MySQL, Valkey, and Mailpit";
      path = ../../templates/local-services;
    };
    node = {
      description = "TypeScript Node.js service with pnpm, tsx, Vitest, and a Nix dev shell";
      path = ../../templates/node;
    };
    python = {
      description = "Python project with uv, pytest, ruff, pyright, and a Nix dev shell";
      path = ../../templates/python;
    };
    rust = {
      description = "Rust binary project with cargo, rustfmt, clippy, rust-analyzer, and a Nix dev shell";
      path = ../../templates/rust;
    };
  };
}
