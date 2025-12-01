#!/usr/bin/env node
/**
 * send-message.ts - Sends a message to the conversation
 *
 * Used by agents to communicate with the user via the Cockpit chat.
 *
 * Usage:
 *   node dist/send-message.js --message "..." --role "..."
 *
 * Arguments:
 *   --message    The message content (REQUIRED)
 *   --role       The sender role: green (default), blue, system
 *
 * Environment:
 *   CONVERSATION_ID  - Conversation to post to
 *   PROJECT_ID       - Project identifier
 *   SUPABASE_URL     - Database URL
 *   SUPABASE_KEY     - Database key
 */

import { createClient } from "@supabase/supabase-js";

function parseArgs(): { message: string; role: string } {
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

  if (!result.message) {
    console.error("ERROR: --message is required");
    console.error("");
    console.error('Usage: send-message.js --message "..." --role "green"');
    process.exit(1);
  }

  return {
    message: result.message,
    role: result.role || "green",
  };
}

async function main() {
  const args = parseArgs();
  let conversationId = process.env.CONVERSATION_ID;
  const projectId = process.env.PROJECT_ID;

  const supabaseUrl = process.env.SUPABASE_URL;
  const supabaseKey = process.env.SUPABASE_KEY;

  if (!supabaseUrl || !supabaseKey) {
    console.error("ERROR: SUPABASE_URL and SUPABASE_KEY are required");
    process.exit(1);
  }

  const client = createClient(supabaseUrl, supabaseKey);

  // If no conversation_id, try to find or create one
  if (!conversationId && projectId) {
    // Try to find an active conversation
    const { data: conversations } = await client
      .from("conversations")
      .select("id")
      .eq("project_id", projectId)
      .eq("status", "active")
      .order("updated_at", { ascending: false })
      .limit(1);

    if (conversations && conversations.length > 0) {
      conversationId = conversations[0].id;
    } else {
      // Create a new conversation
      const { data: newConv, error } = await client
        .from("conversations")
        .insert({
          project_id: projectId,
          title: "Agent Communication",
          status: "active",
        })
        .select()
        .single();

      if (error) {
        console.error(`ERROR: Could not create conversation: ${error.message}`);
        process.exit(1);
      }

      conversationId = newConv.id;
      console.log(`Created new conversation: ${conversationId}`);
    }
  }

  if (!conversationId) {
    console.error(
      "ERROR: CONVERSATION_ID or PROJECT_ID is required to send a message"
    );
    process.exit(1);
  }

  // Insert message
  const { data: message, error } = await client
    .from("messages")
    .insert({
      conversation_id: conversationId,
      role: args.role,
      content: args.message,
    })
    .select()
    .single();

  if (error) {
    console.error(`ERROR: Could not send message: ${error.message}`);
    process.exit(1);
  }

  console.log(`Message sent successfully!`);
  console.log(`  ID: ${message.id}`);
  console.log(`  Conversation: ${conversationId}`);
  console.log(`  Role: ${args.role}`);
}

main().catch((err) => {
  console.error(`Fatal error: ${err}`);
  process.exit(1);
});
