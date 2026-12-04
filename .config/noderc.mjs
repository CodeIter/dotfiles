#!/usr/bin/env node

// Avoid names that clash with Node globals such as process, global, or require,
// because the rc file's exports overwrite globals with the same name.

import { userInfo, hostname } from 'node:os';
import {
  cpSync, existsSync, mkdirSync, readdirSync, readFileSync,
  renameSync, rmSync, statSync,
} from 'node:fs';
import { execSync, spawnSync } from 'node:child_process';
import { basename, join, resolve } from 'node:path';

export const PROMPT = `node: ${userInfo().username}@${hostname()} > `;
//export const PROMPT = () => { return `NODEJS >> ` }

console.log(`Welcome Sir...\n`);

// ------------------------------------------------------------------------------
// Utility Functions
// ------------------------------------------------------------------------------

// If dest is an existing directory, the source goes inside it (like cp/mv).
const resolveDest = (src, dest) => {
  const d = resolve(dest);
  return existsSync(d) && statSync(d).isDirectory() ? join(d, basename(src)) : d;
};

// List a directory, marking subdirectories with a trailing slash.
export const ls = (dir = '.') =>
readdirSync(dir, { withFileTypes: true })
.map((d) => (d.isDirectory() ? `${d.name}/` : d.name));

// Print a file's contents as text.
export const cat = (file) => readFileSync(resolve(file), 'utf8');

// File size in bytes.
export const size = (file) => statSync(resolve(file)).size;

// Run a shell command and return its output as a string.
export const sh = (cmd) => execSync(cmd, { encoding: 'utf8' });

// Find the path of an executable.
export const which = (name) => sh(`command -v ${name}`).trim();

// Create a directory. Pass { recursive: true } to create parents too (like mkdir -p).
export const mkdir = (dir, { recursive = false } = {}) => {
  const d = resolve(dir);
  mkdirSync(d, { recursive });
  return d;
};

/**
 * Copy a file or directory (directories are copied recursively).
 *
 * Differences from the cp command:
 * - Directories are copied without -r; cp requires -r for directories.
 * - Symlinks are copied as links, not followed (like cp -R / -P).
 * - Timestamps are preserved (like cp -p), but ownership is not (cp -a would keep it).
 * - Permissions are preserved, as in cp.
 * - Existing destination files are overwritten silently; there is no -n or -i.
 * - Errors are thrown as exceptions instead of printed as messages.
 */
export const cp = (src, dest) => {
  const s = resolve(src);
  const d = resolveDest(s, dest);
  cpSync(s, d, { recursive: true, preserveTimestamps: true });
  return d;
};

/**
 * Move or rename a file or directory. Falls back to copy+delete across filesystems.
 * Two differences remain:
 * - Ownership isn't preserved. cpSync doesn't copy the owner or group,
 *     but mv keeps them when it can. This matters mainly when moving files
 *     between users or into system directories.
 * - Extended attributes aren't preserved, such as ACLs or SELinux labels.
 *   Standard mv keeps these on the same filesystem and, depending on the tool,
 *   across filesystems.
 */
export const mv = (src, dest) => {
  const s = resolve(src);
  const d = resolveDest(s, dest);
  try {
    /* rename() is a metadata change inside a single filesystem.
     * It only updates the directory entry, so the file's data never moves.
     * When the source and destination are on different filesystems,
     * such as /home and an external drive, the kernel can't do that
     * and returns EXDEV ("cross-device link").
     * The real mv command handles this the same way: it copies the data,
     * then removes the original.
     */
    renameSync(s, d);
  } catch (err) {
    if (err.code !== 'EXDEV') throw err;
    // cpSync copies the file or directory to the destination.
    cpSync(s, d, { recursive: true, preserveTimestamps: true });
    // Only if the copy succeeds, rmSync deletes the source.
    rmSync(s, { recursive: true, force: true });
  }
  return d;
};

// Run a command with /bin/bash -c, showing its output directly. Returns the exit status.
export const bash = (cmd) =>
spawnSync('/bin/bash', ['-c', cmd], { stdio: 'inherit' }).status;
