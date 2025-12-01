#!/usr/bin/env node
/**
 * pause-project.ts - Pauses a project
 *
 * Sets the project status to "paused". The project will resume when
 * a user sends a message.
 *
 * Usage:
 *   node dist/pause-project.js
 *
 * Environment:
 *   PROJECT_ID     - Project to pause
 *   SUPABASE_URL   - Database URL
 *   SUPABASE_KEY   - Database key
 */

import { createDatabase } from "./db/supabase.js";

async function main() {
  const projectId = process.env.PROJECT_ID;

  if (!projectId) {
    console.error("ERROR: PROJECT_ID environment variable is required");
    process.exit(1);
  }

  const db = createDatabase();

  // Update project status
  await db.updateProjectStatus(projectId, "paused");

  console.log(`Project ${projectId} paused successfully.`);
  console.log("The project will resume when a user sends a message.");
}

main().catch((err) => {
  console.error(`Fatal error: ${err}`);
  process.exit(1);
});
