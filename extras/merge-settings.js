#!/usr/bin/env node
// unified skill kit: add or remove the kit's entries in a Claude Code settings file.
//
//   node merge-settings.js apply  <settings.json> <entries.json>... [--dry-run]
//   node merge-settings.js remove <settings.json> <entries.json>... [--dry-run]
//   node merge-settings.js status <settings.json> <entries.json>...
//
// An entries file holds "skillOverrides" (merged skill by skill) and/or plain top-level
// settings such as "outputStyle".
// apply  adds each entry that isn't there yet. An entry you already set to another value is kept.
// remove deletes only entries that still have the kit's value.
// status prints "<set> of <total>".
// Every other setting is kept. If the settings file isn't valid JSON, nothing is changed (exit 3).
'use strict';

const fs = require('fs');
const path = require('path');

function readJson(file, allowMissing) {
  let text;
  try {
    text = fs.readFileSync(file, 'utf8');
  } catch (err) {
    if (allowMissing && err.code === 'ENOENT') return null;
    throw err;
  }
  if (text.charCodeAt(0) === 0xfeff) text = text.slice(1); // byte-order mark, as written by Windows PowerShell 5
  if (!text.trim()) return {};
  return JSON.parse(text);
}

function isPlainObject(value) {
  return value !== null && typeof value === 'object' && !Array.isArray(value);
}

function isScalar(value) {
  return ['string', 'number', 'boolean'].includes(typeof value);
}

function main() {
  const args = process.argv.slice(2);
  const dryRun = args.includes('--dry-run');
  const [mode, settingsPath, ...entryFiles] = args.filter((a) => a !== '--dry-run');
  if (!['apply', 'remove', 'status'].includes(mode) || !settingsPath || entryFiles.length === 0) {
    console.error('Usage: node merge-settings.js apply|remove|status <settings.json> <entries.json>... [--dry-run]');
    process.exit(2);
  }

  let settings;
  try {
    settings = readJson(settingsPath, true);
  } catch (err) {
    console.error(`Couldn't read ${settingsPath} as JSON (${err.message}). Nothing was changed.`);
    process.exit(3);
  }
  if (settings === null) settings = {};
  if (!isPlainObject(settings)) {
    console.error(`${settingsPath} doesn't hold a JSON object. Nothing was changed.`);
    process.exit(3);
  }

  // Collect the kit's entries.
  const wantedSkills = {};
  const wantedTop = {};
  for (const file of entryFiles) {
    const data = readJson(file, false);
    if (!isPlainObject(data)) continue;
    for (const [key, value] of Object.entries(data)) {
      if (key === 'skillOverrides' && isPlainObject(value)) Object.assign(wantedSkills, value);
      else if (isScalar(value)) wantedTop[key] = value;
    }
  }
  const overrides = isPlainObject(settings.skillOverrides) ? settings.skillOverrides : {};
  const entries = [
    ...Object.entries(wantedSkills).map(([name, value]) => ({
      kind: 'skill',
      name,
      label: name,
      value,
      has: () => name in overrides,
      get: () => overrides[name],
      set: () => { overrides[name] = value; },
      del: () => { delete overrides[name]; },
    })),
    ...Object.entries(wantedTop).map(([key, value]) => ({
      kind: 'top',
      name: key,
      label: `${key}: ${value}`,
      value,
      has: () => key in settings,
      get: () => settings[key],
      set: () => { settings[key] = value; },
      del: () => { delete settings[key]; },
    })),
  ];

  if (mode === 'status') {
    const set = entries.filter((e) => e.has() && e.get() === e.value);
    console.log(`${set.length} of ${entries.length}`);
    return;
  }

  const changedSkills = [];
  const changedTop = [];
  const already = [];
  const yours = [];
  for (const e of entries) {
    const target = e.kind === 'skill' ? changedSkills : changedTop;
    if (mode === 'apply') {
      if (!e.has()) {
        e.set();
        target.push(e.label);
      } else if (e.get() === e.value) {
        already.push(e.label);
      } else {
        yours.push(`${e.name} (${JSON.stringify(e.get())})`);
      }
    } else if (e.has() && e.get() === e.value) {
      e.del();
      target.push(e.label);
    } else if (e.has()) {
      yours.push(`${e.name} (${JSON.stringify(e.get())})`);
    }
  }

  const changedCount = changedSkills.length + changedTop.length;
  if (changedCount > 0) {
    if (Object.keys(overrides).length > 0) settings.skillOverrides = overrides;
    else delete settings.skillOverrides;
    if (!dryRun) {
      fs.mkdirSync(path.dirname(path.resolve(settingsPath)), { recursive: true });
      // Write in place so a symlinked settings file stays a symlink.
      fs.writeFileSync(settingsPath, JSON.stringify(settings, null, 2) + '\n');
    }
  }

  const verb = mode === 'apply' ? (dryRun ? 'Would add' : 'Added') : dryRun ? 'Would remove' : 'Removed';
  if (changedSkills.length > 0) {
    const values = [...new Set(Object.values(wantedSkills))].join('/');
    console.log(`${verb} skillOverrides (${values}): ${changedSkills.join(', ')}`);
  }
  for (const label of changedTop) console.log(`${verb} ${label}`);
  if (already.length > 0) console.log(`Already set: ${already.join(', ')}`);
  if (yours.length > 0) console.log(`Left as you set them: ${yours.join(', ')}`);
  if (changedCount === 0 && already.length === 0 && yours.length === 0) console.log('Nothing to change.');
}

main();
