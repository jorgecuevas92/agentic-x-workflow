/**
 * Bootstrap a new X-Workflow task directory with initial state.json and approvals folder.
 *
 * Usage:
 *   node workflows/x-workflow/bootstrap-task.mjs <task-slug> [problem-hint]
 *
 * Example:
 *   node workflows/x-workflow/bootstrap-task.mjs playback-skips-at-140bpm "skips notes above 140 BPM"
 */

import { mkdir, writeFile } from 'node:fs/promises';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const TASKS_DIR = join(__dirname, 'tasks');

const PIPELINE = [
  { id: '01', agent: 'observer', artifact: '01-observation.md', type: 'agent' },
  { id: '02', agent: 'data-gatherer', artifact: '02-evidence.md', type: 'agent' },
  { id: '03', agent: 'analyst', artifact: '03-analysis.md', type: 'agent' },
  { id: '04', agent: 'hypothesizer', artifact: '04-hypotheses.md', type: 'agent' },
  { id: '05', agent: 'experiment-designer', artifact: '05-experiments.md', type: 'agent' },
  { id: '06', agent: 'problem-definer', artifact: '06-problem.md', type: 'agent' },
  { id: '07', agent: 'researcher', artifact: '07-research.md', type: 'agent' },
  { id: '08', agent: 'brainstormer', artifact: '08-ideas.md', type: 'agent' },
  { id: '09', agent: 'modeler', artifact: '09-model.md', type: 'agent' },
  {
    id: '10',
    agent: 'prototyper',
    artifact: '10-prototype.md',
    type: 'agent',
    skipIf: '!prototypeRequired',
  },
  { id: '11', agent: 'spec-author', artifact: '11-spec.md', type: 'agent' },
  { id: '12', agent: 'implementer', artifact: '12-journal.md', type: 'agent' },
  { id: '13', agent: 'validate-results', artifact: '13-validation.md', type: 'skill' },
  { id: '14', agent: 'write-retrospective', artifact: '14-retrospective.md', type: 'skill' },
];

function slugValid(slug) {
  return /^[a-z0-9]+(-[a-z0-9]+)*$/.test(slug);
}

async function main() {
  const [taskSlug, ...hintParts] = process.argv.slice(2);
  const problemHint = hintParts.join(' ').trim() || null;

  if (!taskSlug || !slugValid(taskSlug)) {
    console.error('Usage: node bootstrap-task.mjs <task-slug> [problem-hint]');
    console.error('  task-slug must be kebab-case, e.g. playback-skips-at-140bpm');
    process.exit(1);
  }

  const taskDir = join(TASKS_DIR, taskSlug);
  const approvalsDir = join(taskDir, 'approvals');
  const now = new Date().toISOString();

  const state = {
    taskId: taskSlug,
    taskSlug,
    threadId: `cursor-chat-${taskSlug}`,
    createdAt: now,
    updatedAt: now,
    status: 'active',
    currentAgent: 'observer',
    nextAgent: 'data-gatherer',
    problemHint,
    prototypeRequired: null,
    prototypeReason: null,
    pipeline: PIPELINE.map((entry, index) => ({
      ...entry,
      status: index === 0 ? 'running' : 'pending',
      approved: false,
      approvedAt: null,
      approvedBy: null,
    })),
    regressions: [],
    history: [
      {
        at: now,
        agent: 'conductor',
        action: 'task_created',
        note: problemHint ?? undefined,
      },
      {
        at: now,
        agent: 'observer',
        action: 'agent_started',
      },
    ],
  };

  await mkdir(approvalsDir, { recursive: true });
  await writeFile(join(taskDir, 'state.json'), JSON.stringify(state, null, 2) + '\n');

  console.log(`Created task: workflows/x-workflow/tasks/${taskSlug}/`);
  console.log(`  state.json initialized`);
  console.log(`  approvals/ created`);
  console.log(`  First agent: observer (01)`);
  if (problemHint) console.log(`  Problem hint: ${problemHint}`);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
