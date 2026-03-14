#!/usr/bin/env node

import { execSync } from "node:child_process";
import { existsSync, mkdirSync, cpSync, readdirSync, chmodSync } from "node:fs";
import { resolve, join, dirname } from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = dirname(fileURLToPath(import.meta.url));
const ROOT = resolve(__dirname, "..");
const SKILLS_SRC = join(ROOT, "skills");
const HOOKS_SRC = join(ROOT, "hooks");

const args = process.argv.slice(2);
const command = args[0];

function usage() {
  console.log(`
squad-cc — Persistent AI agent teams for Claude Code

Usage:
  npx squad-cc install [OPTIONS]        Install skills + hooks
  npx squad-cc init                     Shortcut: install here + remind to /squad-init

Install options:
  --global, -g    Install to ~/.claude/ (all projects)
  --path <dir>    Install to a specific project (default: current directory)

Examples:
  npx squad-cc install                  Install into current project
  npx squad-cc install --global         Install globally
  npx squad-cc install --path ../other  Install into another project
  `.trim());
}

function install(opts) {
  let dest;
  if (opts.global) {
    dest = join(process.env.HOME, ".claude");
  } else {
    dest = join(opts.path || process.cwd(), ".claude");
  }

  const skillsDest = join(dest, "skills");
  const hooksDest = join(dest, "hooks");

  // Create destinations
  mkdirSync(skillsDest, { recursive: true });
  mkdirSync(hooksDest, { recursive: true });

  // Copy skills
  const skills = readdirSync(SKILLS_SRC, { withFileTypes: true })
    .filter((d) => d.isDirectory())
    .map((d) => d.name);

  for (const skill of skills) {
    cpSync(join(SKILLS_SRC, skill), join(skillsDest, skill), { recursive: true });
  }

  // Copy hooks (exclude test file)
  if (existsSync(HOOKS_SRC)) {
    const hooks = readdirSync(HOOKS_SRC).filter(
      (f) => f.endsWith(".sh") && f !== "test-hooks.sh"
    );
    for (const hook of hooks) {
      cpSync(join(HOOKS_SRC, hook), join(hooksDest, hook));
      chmodSync(join(hooksDest, hook), 0o755);
    }
    console.log("");
    console.log(`Hooks installed:`);
    hooks.forEach((h) => console.log(`  - ${h}`));
  }

  console.log("");
  console.log(`Squad CC installed to ${dest}/`);
  console.log("");
  console.log(`Skills installed:`);
  skills.forEach((s) => console.log(`  - ${s}`));
  console.log("");
  console.log(`Next: run /squad-init in Claude Code to bootstrap .squad/ in your project.`);
}

function parseInstallOpts(args) {
  const opts = { global: false, path: null };
  for (let i = 0; i < args.length; i++) {
    if (args[i] === "--global" || args[i] === "-g") {
      opts.global = true;
    } else if (args[i] === "--path" || args[i] === "-p") {
      opts.path = args[++i];
    } else if (!args[i].startsWith("-")) {
      opts.path = args[i];
    }
  }
  return opts;
}

// Main
switch (command) {
  case "install": {
    const opts = parseInstallOpts(args.slice(1));
    install(opts);
    break;
  }
  case "init": {
    // Install here, then prompt
    install({ global: false, path: process.cwd() });
    console.log("");
    console.log("Now open Claude Code in this project and run: /squad-init");
    break;
  }
  case "--help":
  case "-h":
  case "help":
  case undefined:
    usage();
    break;
  default:
    console.error(`Unknown command: ${command}`);
    usage();
    process.exit(1);
}
