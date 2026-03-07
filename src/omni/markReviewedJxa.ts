import { runCommand } from "../util/command.js";

function escapeForSingleQuotedJs(value: string): string {
  return value.replace(/\\/g, "\\\\").replace(/'/g, "\\'");
}

export async function markProjectReviewed(projectId: string): Promise<void> {
  const id = escapeForSingleQuotedJs(projectId);

  const script = `
const of = Application('OmniFocus');
const doc = of.defaultDocument();
const project = doc.flattenedProjects.byId('${id}');
if (!project) {
  throw new Error('Project not found: ${id}');
}
project.lastReviewDate = new Date();
project.nextReviewDate = null;
`;

  const result = await runCommand("osascript", ["-l", "JavaScript", "-e", script], {
    timeoutMs: 25_000,
  });

  if (result.code !== 0) {
    throw new Error(`Failed to mark project reviewed: ${result.stderr || result.stdout}`);
  }
}
