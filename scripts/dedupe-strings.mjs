import { readFileSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';

/**
 * Strategy:
 * 1) Per-file: remove duplicate entries by keeping the FIRST occurrence of each "name".
 * 2) Cross-language: keep key sets aligned (optional): emit report; do not auto-add missing keys by default.
 *    (Because auto-filling values is business-specific; we can enable after you confirm.)
 */

const ROOT = resolve(process.cwd());
const targets = {
    base: resolve(ROOT, 'AppScope/resources/base/element/string.json'),
    zh_CN: resolve(ROOT, 'AppScope/resources/zh_CN/element/string.json'),
    en_US: resolve(ROOT, 'AppScope/resources/en_US/element/string.json'),
};

function loadJSON(path) {
    return JSON.parse(readFileSync(path, 'utf8'));
}

function stableStringify(obj) {
    // Keep readable 4-space formatting similar to repo style.
    return JSON.stringify(obj, null, 4) + '\n';
}

function dedupeStringArray(arr) {
    const seen = new Set();
    const out = [];
    const removed = [];
    for (const it of arr) {
        const name = it?.name;
        if (!name) {
            out.push(it);
            continue;
        }
        if (seen.has(name)) {
            removed.push(name);
            continue;
        }
        seen.add(name);
        out.push(it);
    }
    return { out, removed };
}

function main() {
    const report = {
        perFile: {},
        keySets: {},
        missing: {},
    };

    const objs = {};
    for (const [lang, path] of Object.entries(targets)) {
        const obj = loadJSON(path);
        const arr = Array.isArray(obj.string) ? obj.string : [];

        const { out, removed } = dedupeStringArray(arr);
        report.perFile[lang] = {
            path,
            originalCount: arr.length,
            newCount: out.length,
            removedCount: removed.length,
            removedNamesSample: Array.from(new Set(removed)).slice(0, 50),
        };

        obj.string = out;
        objs[lang] = obj;

        report.keySets[lang] = new Set(out.map((x) => x?.name).filter(Boolean));
    }

    // Cross-language key set diff (report only)
    const allKeys = new Set();
    for (const s of Object.values(report.keySets)) {
        for (const k of s) allKeys.add(k);
    }
    for (const [lang, s] of Object.entries(report.keySets)) {
        const missing = [...allKeys].filter((k) => !s.has(k)).sort();
        report.missing[lang] = {
            missingCount: missing.length,
            missingSample: missing.slice(0, 50),
        };
    }

    // Write back only if --write
    const doWrite = process.argv.includes('--write');
    if (doWrite) {
        for (const [lang, obj] of Object.entries(objs)) {
            writeFileSync(targets[lang], stableStringify(obj), 'utf8');
        }
    }

    // Print report to stdout
    const simple = {
        perFile: report.perFile,
        missing: report.missing,
    };
    console.log(JSON.stringify(simple, null, 2));

    if (!doWrite) {
        console.error('\nNOTE: Dry-run only. Re-run with --write to apply changes.');
    }

    // Exit non-zero if still has duplicates (should be none after dedupe)
    // We still provide a basic safety check.
    let dupLeft = 0;
    for (const [lang, obj] of Object.entries(objs)) {
        const names = obj.string.map((x) => x?.name).filter(Boolean);
        const seen = new Set();
        for (const n of names) {
            if (seen.has(n)) dupLeft++;
            seen.add(n);
        }
    }
    if (dupLeft) {
        process.exitCode = 2;
    }
}

main();
