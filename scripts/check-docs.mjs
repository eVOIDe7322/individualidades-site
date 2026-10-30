import { createHash } from 'node:crypto';
import { existsSync, readdirSync, readFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const errors = [];
const read = (p) => readFileSync(path.join(root, p), 'utf8');
const json = (p) => JSON.parse(read(p));
const fail = (message) => errors.push(message);
const ignored = new Set(['.git', '.worktrees', 'node_modules', 'tmp', 'dist', 'coverage']);
function walk(dir) {
  return readdirSync(dir, { withFileTypes: true }).flatMap((entry) => {
    if (ignored.has(entry.name)) return [];
    const full = path.join(dir, entry.name);
    return entry.isDirectory() ? walk(full) : [full];
  });
}
const files = walk(root);
const markdown = files.filter((p) => p.endsWith('.md'));
const required = ['AGENTS.md', 'README.md', 'apps/web/AGENTS.md', 'supabase/AGENTS.md',
  ...['PRODUCT','GLOSSARY','BUSINESS_RULES','DOMAIN_MODEL','CONTENT_MODEL','PERMISSIONS',
    'SHARING','VERSIONING','SECURITY','DATA_MODEL','ARCHITECTURE','DESIGN_SYSTEM','UX_FLOWS',
    'TEST_STRATEGY','OPEN_DECISIONS','PENPOT_NOTES','BOOTSTRAP_PLAN','SOURCES','ROADMAP']
    .map((name) => 'docs/' + name + '.md'),
  'docs/book/README.md', 'docs/book/TOC.md', 'docs/book/INVENTORY.md',
  'docs/spec/README.md', 'docs/rq/RQ-000-TEMPLATE.md',
  'docs/MULTI_RPG_ADAPTATION.md', 'docs/BOOTSTRAP_AI_FIRST_PROMPT.md',
  'docs/core/README.md', 'docs/core/RULE_NAMESPACES.md',
  'docs/systems/individualidades/README.md', 'docs/systems/individualidades/DOMAIN_MODEL.md',
  'docs/systems/individualidades/GLOSSARY.md',
  'docs/adr/ADR-018-multi-rpg-platform-architecture.md'];
for (const file of required) {
  if (!existsSync(path.join(root, file))) fail('Missing required document: ' + file);
}
for (const file of markdown) {
  const text = readFileSync(file, 'utf8');
  if (text.includes('\uFFFD')) fail('Replacement character in ' + path.relative(root,file));
  for (const match of text.matchAll(/\[[^\]]*\]\(([^)]+)\)/g)) {
    let target = match[1].trim().replace(/^<|>$/g, '');
    if (/^(?:https?:|mailto:|#)/i.test(target)) continue;
    target = decodeURIComponent(target.split('#')[0]);
    if (!existsSync(path.resolve(path.dirname(file), target))) {
      fail('Broken local link: ' + path.relative(root, file) + ' -> ' + target);
    }
  }
}
const prefixes = '(?:(?:CORE|IND)-[A-Z]+|AUTH|ACCESS|ACCOUNT|CHAR|SHARE|TEMPLATE|TRASH|CONTENT|COND|CALC|SAVE|VERSION|DESIGN|ENV|UX|SEC|BOOK|PENPOT|SPEC|ADR|DECISION)';
for (const file of markdown) {
  const relative = path.relative(root, file).replaceAll(path.sep, '/');
  const isSpec = /^docs\/spec\/SPEC-\d{3}\.md$/.test(relative);
  const isRq = /^docs\/rq\/RQ-\d{3}-/.test(relative) && !relative.includes('RQ-000-');
  if ((isSpec || isRq) && !/^Scope: (?:CORE|CROSS-CUTTING|SYSTEM\/[A-Za-z0-9-]+)[.\s]/m.test(readFileSync(file, 'utf8'))) {
    fail('Missing architecture Scope in ' + relative);
  }
}
const normalizeNewlines = (text) => text.replace(/\r\n?/g, '\n');
const definitions = new Set();
for (const file of markdown) {
  const text = normalizeNewlines(readFileSync(file, 'utf8'));
  for (const match of text.matchAll(new RegExp('^(?:#{1,3} |\\| )(' + prefixes + '-[0-9]{3})(?:[ \\n|—])', 'gm'))) {
    definitions.add(match[1]);
  }
}
for (const file of markdown) {
  const text = normalizeNewlines(readFileSync(file, 'utf8')).replace(/^>.*$/gm, '').replace(/```[\s\S]*?```/g, '');
  for (const match of text.matchAll(new RegExp('\\b' + prefixes + '-[0-9]{3}\\b', 'g'))) {
    if (!definitions.has(match[0])) fail('Undefined ID ' + match[0] + ' in ' + path.relative(root,file));
  }
}
const notes = normalizeNewlines(read('docs/PENPOT_NOTES.md'));
const source = json('docs/sources/penpot-comments-2026-10-23.json');
const inventory = json('docs/sources/penpot-inventory-2026-10-23.json');
const boardIds = new Set(inventory.boards.map((board) => board.id));
const threadIds = new Set();
const targetEvidence = json('docs/sources/penpot-comment-targets-2026-10-23.json');
for (const thread of source.threads) {
  if (threadIds.has(thread.seq)) fail('Duplicate thread ' + thread.seq);
  threadIds.add(thread.seq);
  const target = targetEvidence.targets.find((item) => item.seq === thread.seq);
  if (!target || target.boardId !== thread.boardId) fail('Target/board mismatch for thread ' + thread.seq);
  const id = 'PENPOT-' + String(thread.seq).padStart(3, '0');
  if (!notes.includes('## ' + id + '\n')) fail('Unmapped thread ' + id);
  if (!boardIds.has(thread.boardId)) fail('Unknown board for ' + id);
  const quote = thread.comments.map((comment) => comment.content)
    .join('\n\n--- Resposta ---\n\n').split('\n').map((line) => line ? '> ' + line : '>').join('\n');
  if (!notes.includes(quote)) fail('Original comment missing/changed: ' + id);
}
const headings = [...notes.matchAll(/^## PENPOT-[0-9]{3}$/gm)];
if (headings.length !== source.threads.length) fail('Thread heading count differs from source');
const book = json('docs/sources/book-inventory.json');
const bookText = read('docs/book/INVENTORY.md');
for (const record of book) {
  if (!bookText.includes('## ' + record.id + ' — ' + record.name)) fail('Missing book record ' + record.id);
}
if (new Set(book.map((record) => record.id)).size !== book.length) fail('Duplicate BOOK ID');
if (new Set(book.map((record) => record.chapter)).size !== 10) fail('Book chapter coverage is incomplete');
for (const [level, title, page] of json('docs/sources/book-outline.json')) {
  if (!Number.isInteger(level) || !Number.isInteger(page) || page < 1 || page > 152) fail('Invalid book outline page');
  if (title.trim() && !read('docs/book/TOC.md').includes(title.trim())) fail('Unmapped outline: ' + title);
}
const expectedHash = 'f43417074489ca753db471db6bac4d24d760376f524ed8ba5f65cd9acb199530';
const hash = createHash('sha256').update(readFileSync(path.join(root,'references/Individualidades.pdf'))).digest('hex');
if (hash !== expectedHash) fail('Reference PDF changed: update edition evidence explicitly');
const currentBook = json('docs/sources/book-edition-2026-10-28.json');
const currentPath = path.resolve(root, currentBook.sourcePath);
if (!currentPath.startsWith(path.resolve(root, 'references/individualidades') + path.sep)) {
  fail('Current book must be archived under references/individualidades');
} else if (!existsSync(currentPath)) {
  fail('Current book archive is missing');
} else if (createHash('sha256').update(readFileSync(currentPath)).digest('hex') !== currentBook.sha256) {
  fail('Current book changed: update edition evidence explicitly');
}
const revision = json('docs/sources/penpot-individualidades-revision-2026-10-28.json');
if (revision.threads.length !== 18 || new Set(revision.threads.map((t) => t.seq)).size !== 18) {
  fail('Revision comment capture must preserve 18 distinct threads');
}
for (const thread of revision.threads) {
  if (!notes.includes('### PENPOT-' + thread.seq + '\n')) fail('Unmapped revision thread ' + thread.seq);
  for (const comment of thread.comments) {
    const quote = comment.content.split('\n').map((line) => '> ' + line).join('\n');
    if (!notes.includes(quote)) fail('Revision comment missing/changed: ' + thread.seq);
  }
}
for (let i = 1; i <= 19; i++) {
  if (!existsSync(path.join(root,'docs/spec/SPEC-' + String(i).padStart(3,'0') + '.md'))) fail('Missing SPEC ' + i);
}
if (errors.length) {
  console.error(errors.join('\n'));
  process.exitCode = 1;
} else {
  console.log('Documentation OK: ' + markdown.length + ' Markdown files; ' + definitions.size +
    ' referenced definitions; ' + source.threads.length + ' historical and ' + revision.threads.length +
    ' revision threads preserved; ' + book.length + ' historical book concepts; both PDF hashes checked. No application tests executed.');
}
