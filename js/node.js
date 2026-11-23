const { spawn } = require('child_process');

const command = '{command}';

const child = spawn(command, [],  { shell: true });

child.stdout.on('data', (data) => {
  console.log(`stdout: ${data}`);
});

child.stderr.on('data', (data) => {
  console.error(`stderr: ${data}`);
});
child.on('error', (error) => {
  console.error(`Error: ${error}`);
});
child.on('close', (code) => {
  console.log(`child process exited with code ${code}`);
});