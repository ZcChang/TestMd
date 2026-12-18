const fs = require('node:fs');
const path = require('node:path');

const projectRoot = process.cwd();
const moduleRoots = discoverModuleRoots(projectRoot);

if (moduleRoots.length === 0) {
  console.error('未找到 entry、features/* 或 modules/* 模块。');
  process.exit(2);
}

const businessRoots = moduleRoots.filter((moduleRoot) => {
  return moduleRoot.kind === 'features' || moduleRoot.kind === 'modules';
});
const violations = [];

for (const moduleRoot of moduleRoots) {
  const registeredPages = readRegisteredPages(moduleRoot, violations);
  const sourceFiles = listSourceFiles(moduleRoot.etsRoot);

  for (const sourceFile of sourceFiles) {
    const source = fs.readFileSync(sourceFile, 'utf8');
    const relativeFile = toPosix(path.relative(projectRoot, sourceFile));

    checkPattern(source, /\brouter\s*\.\s*(?:pushUrl|replaceUrl|back)\s*\(/g, 'R1', relativeFile, violations);
    checkPattern(source, /\b(?:any|unknown)\b|\bas\s+any\b/g, 'R2', relativeFile, violations);
    checkPattern(source, /@(Component|Observed|State|Prop|Link|Watch|Provide|Consume|ObjectLink|StorageLink|StorageProp)\b/g, 'R3', relativeFile, violations);
    checkPattern(source, /#[0-9a-fA-F]{3,8}\b/g, 'R4', relativeFile, violations);

    checkBusinessImports(source, sourceFile, moduleRoot, businessRoots, projectRoot, violations);

    const entryMatch = /@Entry\b/.exec(source);
    if (entryMatch) {
      const pagePath = toPosix(path.relative(moduleRoot.etsRoot, sourceFile)).replace(/\.ets$/, '');
      const line = source.slice(0, entryMatch.index).split('\n').length;
      if (!registeredPages.has(pagePath) && !hasArchIgnore(source, line)) {
        addViolation(violations, relativeFile, line, 'R6', `@Entry 页面未在 main_pages.json 注册：${pagePath}`);
      }
    }
  }
}

if (violations.length > 0) {
  for (const violation of violations) {
    console.error(`${violation.file}:${violation.line} [${violation.rule}] ${violation.message}`);
  }
  process.exit(1);
}

console.log(`架构检查通过：扫描 ${moduleRoots.length} 个模块。`);

function discoverModuleRoots(root) {
  const found = [];
  const candidates = [{ directory: 'entry', kind: 'entry' }];

  for (const kind of ['features', 'modules']) {
    const parent = path.join(root, kind);
    if (!fs.existsSync(parent) || !fs.statSync(parent).isDirectory()) {
      continue;
    }
    for (const entry of fs.readdirSync(parent, { withFileTypes: true })) {
      if (entry.isDirectory()) {
        candidates.push({ directory: path.join(kind, entry.name), kind });
      }
    }
  }

  for (const candidate of candidates) {
    const directory = path.join(root, candidate.directory);
    const etsRoot = path.join(directory, 'src', 'main', 'ets');
    if (fs.existsSync(etsRoot) && fs.statSync(etsRoot).isDirectory()) {
      found.push({ directory, etsRoot, kind: candidate.kind, packageName: readPackageName(directory) });
    }
  }
  return found;
}

function listSourceFiles(directory) {
  const files = [];
  const excluded = new Set(['build', 'oh_modules', 'test', 'tests', 'ohosTest', 'mock']);

  function walk(currentDirectory) {
    for (const entry of fs.readdirSync(currentDirectory, { withFileTypes: true })) {
      if (entry.isDirectory() && !excluded.has(entry.name)) {
        walk(path.join(currentDirectory, entry.name));
      } else if (entry.isFile() && entry.name.endsWith('.ets')) {
        files.push(path.join(currentDirectory, entry.name));
      }
    }
  }

  walk(directory);
  return files;
}

function readRegisteredPages(moduleRoot, foundViolations) {
  const profilePath = path.join(moduleRoot.directory, 'src', 'main', 'resources', 'base', 'profile', 'main_pages.json');
  if (!fs.existsSync(profilePath)) {
    return new Set();
  }

  try {
    const profile = JSON.parse(fs.readFileSync(profilePath, 'utf8'));
    return new Set(Array.isArray(profile.src) ? profile.src : []);
  } catch (error) {
    addViolation(foundViolations, toPosix(path.relative(projectRoot, profilePath)), 1, 'R6', 'main_pages.json 不是有效 JSON');
    return new Set();
  }
}

function checkPattern(source, pattern, rule, file, foundViolations) {
  let match = pattern.exec(source);
  while (match !== null) {
    const line = source.slice(0, match.index).split('\n').length;
    if (!hasArchIgnore(source, line)) {
      addViolation(foundViolations, file, line, rule, `检测到禁止项：${match[0]}`);
    }
    match = pattern.exec(source);
  }
}

function checkBusinessImports(source, sourceFile, owner, roots, root, foundViolations) {
  const importPattern = /\b(?:import|export)\s+(?:[\s\S]*?\s+from\s+)?['"]([^'"]+)['"]/g;
  let match = importPattern.exec(source);

  while (match !== null) {
    const specifier = match[1];
    if (specifier.startsWith('.')) {
      const importedPath = path.resolve(path.dirname(sourceFile), specifier);
      const importedOwner = roots.find((candidate) => {
        return importedPath === candidate.directory || importedPath.startsWith(`${candidate.directory}${path.sep}`);
      });
      if (importedOwner && importedOwner.directory !== owner.directory) {
        const relativeFile = toPosix(path.relative(root, sourceFile));
        const line = source.slice(0, match.index).split('\n').length;
        if (!hasArchIgnore(source, line)) {
          addViolation(foundViolations, relativeFile, line, 'R5', `业务模块互引：${owner.directory} → ${importedOwner.directory}`);
        }
      }
    } else {
      const importedOwner = roots.find((candidate) => {
        return candidate.packageName && (specifier === candidate.packageName || specifier.startsWith(`${candidate.packageName}/`));
      });
      if (importedOwner && importedOwner.directory !== owner.directory) {
        const relativeFile = toPosix(path.relative(root, sourceFile));
        const line = source.slice(0, match.index).split('\n').length;
        if (!hasArchIgnore(source, line)) {
          addViolation(foundViolations, relativeFile, line, 'R5', `业务模块互引：${owner.directory} → ${importedOwner.directory}`);
        }
      }
    }
    match = importPattern.exec(source);
  }
}

function addViolation(foundViolations, file, line, rule, message) {
  foundViolations.push({ file, line, rule, message });
}

function hasArchIgnore(source, line) {
  const sourceLine = source.split('\n')[line - 1] || '';
  return /\/\/\s*arch-ignore\s*$/.test(sourceLine);
}

function readPackageName(directory) {
  const packagePath = path.join(directory, 'oh-package.json5');
  if (!fs.existsSync(packagePath)) {
    return '';
  }
  const packageSource = fs.readFileSync(packagePath, 'utf8');
  const match = /"name"\s*:\s*"([^"]+)"/.exec(packageSource);
  return match ? match[1] : '';
}

function toPosix(value) {
  return value.split(path.sep).join('/');
}
