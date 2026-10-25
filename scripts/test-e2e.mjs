import { spawn } from 'node:child_process';
import { setTimeout as delay } from 'node:timers/promises';
import { fileURLToPath } from 'node:url';
import path from 'node:path';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const viteCli = path.join(root, 'apps', 'web', 'node_modules', 'vite', 'bin', 'vite.js');
const playwrightCli = path.join(root, 'node_modules', '@playwright', 'test', 'cli.js');
const baseUrl = 'http://127.0.0.1:4173/';

const vite = spawn(
  process.execPath,
  [viteCli, path.join(root, 'apps', 'web'), '--host', '127.0.0.1', '--port', '4173', '--strictPort'],
  { cwd: root, stdio: 'inherit' },
);

let viteExited;
const viteExit = new Promise((resolve) => {
  vite.once('exit', (code, signal) => {
    viteExited = { code, signal };
    resolve(viteExited);
  });
});

async function waitForServer() {
  const deadline = Date.now() + 30_000;
  while (Date.now() < deadline) {
    if (viteExited) throw new Error(`Vite exited before becoming ready: ${JSON.stringify(viteExited)}`);
    try {
      const response = await fetch(baseUrl);
      if (response.ok) return;
    } catch {
      // The server is still starting.
    }
    await delay(250);
  }
  throw new Error('Vite did not become ready within 30 seconds.');
}

async function stopVite() {
  if (viteExited || vite.exitCode !== null) return;
  vite.kill('SIGTERM');
  const timeout = delay(5_000).then(() => 'timeout');
  if (await Promise.race([viteExit, timeout]) === 'timeout' && process.platform === 'win32') {
    const killer = spawn('taskkill', ['/PID', String(vite.pid), '/T', '/F'], { stdio: 'ignore' });
    await new Promise((resolve) => killer.once('exit', resolve));
    await viteExit;
  }
}

let testExitCode;
try {
  await waitForServer();
  const testProcess = spawn(process.execPath, [playwrightCli, 'test'], {
    cwd: root,
    stdio: 'inherit',
    env: { ...process.env, E2E_EXTERNAL_SERVER: '1' },
  });
  testExitCode = await new Promise((resolve, reject) => {
    testProcess.once('error', reject);
    testProcess.once('exit', (code, signal) => resolve(code ?? (signal ? 1 : 0)));
  });
} catch (error) {
  console.error(error);
  testExitCode = 1;
} finally {
  await stopVite();
}

process.exitCode = testExitCode ?? 1;
