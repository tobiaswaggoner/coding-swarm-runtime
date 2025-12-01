#!/usr/bin/env node
/**
 * create-task.ts - Creates a new task in the database
 *
 * Used by project-manager to delegate work to developers.
 *
 * Usage:
 *   node dist/create-task.js --prompt "..." --branch "..." [--role "..."] [--story-id "..."]
 *
 * Arguments:
 *   --prompt     The task prompt (REQUIRED - this becomes the developer's TASK_PROMPT)
 *   --branch     Target branch
 *   --role       Target role: developer (default), reviewer
 *   --story-id   Story ID for tracking
 *
 * Environment:
 *   PROJECT_ID     - Project identifier
 *   SUPABASE_URL   - Database URL
 *   SUPABASE_KEY   - Database key
 */

import { createDatabase, CreateTaskInput, TaskType } from "./db/supabase.js";

function parseArgs(): {
  prompt: string;
  branch?: string;
  role?: string;
  storyId?: string;
} {
  const args = process.argv.slice(2);
  const result: Record<string, string> = {};

  for (let i = 0; i < args.length; i++) {
    if (args[i].startsWith("--")) {
      const key = args[i].slice(2);
      const value = args[i + 1];
      if (value && !value.startsWith("--")) {
        result[key] = value;
        i++;
      }
    }
  }

  if (!result.prompt) {
    console.error("ERROR: --prompt is required");
    console.error("");
    console.error("Usage: create-task.js --prompt <prompt> --branch <branch>");
    process.exit(1);
  }

  return {
    prompt: result.prompt,
    branch: result.branch,
    role: result.role,
    storyId: result["story-id"],
  };
}

async function main() {
  const args = parseArgs();
  const projectId = process.env.PROJECT_ID;

  if (!projectId) {
    console.error("ERROR: PROJECT_ID environment variable is required");
    process.exit(1);
  }

  const db = createDatabase();

  // Get project info for repo_url
  const project = await db.getProject(projectId);
  if (!project) {
    console.error(`ERROR: Project ${projectId} not found`);
    process.exit(1);
  }

  // Determine addressee based on role
  const role = args.role || "developer";
  const addressee =
    role === "developer" || role === "reviewer"
      ? `worker-${crypto.randomUUID().slice(0, 8)}`
      : `project-mgr-${projectId}`;

  // Determine task type
  let taskType: TaskType = "WORK";
  if (role === "reviewer") {
    taskType = "REVIEW";
  }

  // Build task input
  const input: CreateTaskInput = {
    addressee,
    prompt: args.prompt,
    repo_url: project.repo_url,
    branch: args.branch || project.integration_branch || project.default_branch,
    project_id: projectId,
    task_type: taskType,
    created_by: "project-manager",
  };

  // Create task
  const task = await db.createTask(input);

  console.log(`Task created successfully!`);
  console.log(`  ID: ${task.id}`);
  console.log(`  Addressee: ${task.addressee}`);
  console.log(`  Branch: ${task.branch}`);
  console.log(`  Type: ${task.task_type}`);
  if (args.storyId) {
    console.log(`  Story: ${args.storyId}`);
  }
}

main().catch((err) => {
  console.error(`Fatal error: ${err}`);
  process.exit(1);
});
