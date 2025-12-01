#!/usr/bin/env node
/**
 * generate-prompt.ts - Generates the complete prompt for an agent
 *
 * Builds a comprehensive prompt from:
 * - System prompt (role-specific)
 * - Project context (.ai/ directory)
 * - GitHub context
 * - Trigger context (for project-manager)
 * - Conversation history (if applicable)
 * - Task prompt
 *
 * Usage:
 *   node dist/generate-prompt.js
 *
 * Environment:
 *   AGENT_ROLE          - Role: project-manager, developer, reviewer
 *   RUNTIME_DIR         - Path to runtime repo
 *   PROJECT_ID          - Project identifier (for project-manager)
 *   TASK_PROMPT         - The task to perform
 *   TRIGGERED_BY_TASK_ID - Task that triggered this run
 *   CONVERSATION_ID     - Conversation context
 *   GITHUB_CONTEXT      - Pre-collected GitHub context
 *   SUPABASE_URL        - Database URL (for project-manager)
 *   SUPABASE_KEY        - Database key (for project-manager)
 *
 * Output:
 *   Prints the complete prompt to stdout
 */

import { readFileSync, existsSync, readdirSync } from "fs";
import { join } from "path";
import { createDatabase, Task, Message } from "./db/supabase.js";

interface Config {
  role: string;
  runtimeDir: string;
  projectId?: string;
  taskPrompt?: string;
  triggeredByTaskId?: string;
  conversationId?: string;
  githubContext?: string;
}

async function main() {
  const config: Config = {
    role: process.env.AGENT_ROLE || "developer",
    runtimeDir: process.env.RUNTIME_DIR || "/runtime",
    projectId: process.env.PROJECT_ID,
    taskPrompt: process.env.TASK_PROMPT,
    triggeredByTaskId: process.env.TRIGGERED_BY_TASK_ID,
    conversationId: process.env.CONVERSATION_ID,
    githubContext: process.env.GITHUB_CONTEXT,
  };

  const sections: string[] = [];

  // 1. System Prompt (role-specific)
  const systemPrompt = loadSystemPrompt(config.role, config.runtimeDir);
  sections.push(systemPrompt);

  // 2. Project Context (from .ai/)
  const projectContext = loadProjectContext();
  if (projectContext) {
    sections.push(projectContext);
  }

  // 3. Active Story (especially important for developers)
  const storyContext = loadActiveStory();
  if (storyContext) {
    sections.push(storyContext);
  }

  // 4. GitHub Context
  if (config.githubContext) {
    sections.push(config.githubContext);
  }

  // 5. Trigger Context (for project-manager)
  if (config.role === "project-manager") {
    const triggerContext = await loadTriggerContext(config);
    if (triggerContext) {
      sections.push(triggerContext);
    }

    // 6. Conversation History
    const conversation = await loadConversation(config);
    if (conversation) {
      sections.push(conversation);
    }
  }

  // 7. Task Prompt (THE MOST IMPORTANT PART)
  if (config.taskPrompt) {
    sections.push(`## Aktuelle Aufgabe

**WICHTIG: Dies ist deine primaere Aufgabe. Fuehre sie aus.**

${config.taskPrompt}`);
  }

  // Output
  console.log(sections.join("\n\n---\n\n"));
}

function loadSystemPrompt(role: string, runtimeDir: string): string {
  const systemPromptPath = join(runtimeDir, "roles", role, "system.md");

  if (existsSync(systemPromptPath)) {
    return readFileSync(systemPromptPath, "utf8");
  }

  // Fallback
  return getDefaultSystemPrompt(role);
}

function getDefaultSystemPrompt(role: string): string {
  const prompts: Record<string, string> = {
    "project-manager": `# Project Manager

Du bist der Project Manager im Coding Swarm System.
Du planst und koordinierst. Du implementierst NIEMALS selbst.
Delegiere alle Code-Arbeit mit delegate-task.sh.`,

    developer: `# Developer

Du bist ein Developer im Coding Swarm System.
Implementiere die Aufgabe gemaess den Anforderungen.
Committe und pushe deine Aenderungen am Ende.`,

    reviewer: `# Reviewer

Du bist ein Code Reviewer im Coding Swarm System.
Pruefe den Code auf Qualitaet und Konformitaet.
Dokumentiere deine Findings in .ai/reviews/.`,
  };

  return prompts[role] || prompts["developer"];
}

function loadProjectContext(): string | null {
  const sections: string[] = [];

  // Epic
  const epicPath = "/workspace/.ai/epic/epic.md";
  if (existsSync(epicPath)) {
    const epicContent = readFileSync(epicPath, "utf8");
    sections.push(`### Aktuelles Epic

\`\`\`markdown
${epicContent}
\`\`\``);
  }

  // Context files
  const contextDir = "/workspace/.ai/context";
  if (existsSync(contextDir)) {
    try {
      const files = readdirSync(contextDir).filter((f) => f.endsWith(".md"));
      for (const file of files.slice(0, 3)) {
        // Limit to 3 files
        const content = readFileSync(join(contextDir, file), "utf8");
        const name = file.replace(".md", "").replace(/-/g, " ");
        sections.push(`### ${name}

${content.slice(0, 2000)}${content.length > 2000 ? "\n\n...(truncated)" : ""}`);
      }
    } catch {
      // Ignore errors
    }
  }

  if (sections.length === 0) return null;
  return `## Projekt-Kontext

${sections.join("\n\n")}`;
}

function loadActiveStory(): string | null {
  const activeDir = "/workspace/.ai/stories/active";
  if (!existsSync(activeDir)) return null;

  try {
    const files = readdirSync(activeDir).filter((f) => f.endsWith(".md"));
    if (files.length === 0) return null;

    const storyPath = join(activeDir, files[0]);
    const content = readFileSync(storyPath, "utf8");

    return `## Aktive Story

**Datei**: \`.ai/stories/active/${files[0]}\`

\`\`\`markdown
${content}
\`\`\``;
  } catch {
    return null;
  }
}

async function loadTriggerContext(config: Config): Promise<string | null> {
  if (!config.triggeredByTaskId) {
    return `## Trigger-Kontext

**Typ**: INITIAL
**Beschreibung**: Dies ist ein initialer Run (kein vorheriger Task).`;
  }

  if (!process.env.SUPABASE_URL || !process.env.SUPABASE_KEY) {
    return null;
  }

  try {
    const db = createDatabase();
    const task = await db.getTask(config.triggeredByTaskId);

    if (!task) return null;

    const result = task.result || {};

    if (task.task_type === "USER_MESSAGE") {
      return `## Trigger-Kontext

**Typ**: USER_MESSAGE
**Beschreibung**: Der User hat eine Nachricht geschickt.
Lies die Conversation unten und antworte angemessen.`;
    }

    return `## Trigger-Kontext

**Typ**: TASK_COMPLETED
**Task-ID**: ${task.id}
**Task-Typ**: ${task.task_type || "UNKNOWN"}
**Status**: ${result.success ? "Erfolgreich" : "Fehlgeschlagen"}
**Branch**: ${result.branch || task.branch || "keiner"}
**Zusammenfassung**: ${result.summary || "keine"}
${result.pr_url ? `**PR**: ${result.pr_url}` : ""}
${result.conflicts ? "**WARNUNG**: Merge-Konflikte aufgetreten!" : ""}`;
  } catch (err) {
    console.error(`Warning: Could not load trigger context: ${err}`);
    return null;
  }
}

async function loadConversation(config: Config): Promise<string | null> {
  let conversationId = config.conversationId;

  // Try to get conversation_id from trigger task
  if (!conversationId && config.triggeredByTaskId) {
    try {
      const db = createDatabase();
      const task = await db.getTask(config.triggeredByTaskId);
      if (task?.conversation_id) {
        conversationId = task.conversation_id;
      }
    } catch {
      // Ignore
    }
  }

  if (!conversationId) return null;

  if (!process.env.SUPABASE_URL || !process.env.SUPABASE_KEY) {
    return null;
  }

  try {
    const db = createDatabase();
    const messages = await db.getMessages(conversationId);

    if (messages.length === 0) return null;

    const formatted = messages
      .map((m: Message) => `**${m.role.toUpperCase()}**: ${m.content}`)
      .join("\n\n");

    return `## Conversation

${formatted}`;
  } catch (err) {
    console.error(`Warning: Could not load conversation: ${err}`);
    return null;
  }
}

main().catch((err) => {
  console.error(`Fatal error: ${err}`);
  process.exit(1);
});
