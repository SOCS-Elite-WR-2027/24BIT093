import { spawn } from 'node:child_process';
import process from 'node:process';

const isWindows = process.platform === 'win32';
const npmCmd = isWindows ? 'npm.cmd' : 'npm';

function run(label, args) {
  const child = spawn(npmCmd, args, {
    stdio: 'pipe',
    shell: isWindows,
  });

  child.stdout.on('data', (chunk) => {
    const lines = chunk.toString().split(/\r?\n/);
    for (const line of lines) {
      if (line.trim()) console.log(`[${label}] ${line}`);
    }
  });

  child.stderr.on('data', (chunk) => {
    const lines = chunk.toString().split(/\r?\n/);
    for (const line of lines) {
      if (line.trim()) console.error(`[${label}] ${line}`);
    }
  });

  child.on('exit', (code) => {
    if (code && code !== 0) {
      console.error(`[${label}] exited with code ${code}`);
    }
  });

  return child;
}

console.log('Starting Skillora full-stack dev servers...');
console.log('Backend API : http://localhost:5000');
console.log('Frontend UI : http://localhost:5173');

const backend = run('api', ['--prefix', 'backend', 'run', 'dev']);
const frontend = run('web', ['--prefix', 'frontend', 'run', 'dev']);

function shutdown() {
  backend.kill();
  frontend.kill();
  process.exit(0);
}

process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);
