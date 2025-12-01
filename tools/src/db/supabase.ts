/**
 * Supabase Database Client
 *
 * Provides database operations for the Coding Swarm runtime tools.
 */

import { createClient, SupabaseClient } from "@supabase/supabase-js";

// Types
export interface Task {
  id: string;
  addressee: string;
  status: "pending" | "running" | "completed" | "failed";
  prompt: string;
  repo_url: string | null;
  branch: string | null;
  created_by: string | null;
  created_at: string;
  started_at: string | null;
  completed_at: string | null;
  result: TaskResult | null;
  worker_pod: string | null;
  project_id: string | null;
  task_type: TaskType | null;
  triggered_by_task_id: string | null;
  conversation_id: string | null;
}

export interface TaskResult {
  success: boolean;
  summary: string;
  pr_url?: string;
  pr_number?: number;
  branch?: string;
  conflicts?: boolean;
  decision?: "APPROVE" | "REQUEST_CHANGES" | "REJECT";
  issues?: string[];
  cost_usd?: number;
  duration_ms?: number;
}

export type TaskType =
  | "CODE"
  | "MERGE"
  | "REVIEW"
  | "FIX"
  | "PR"
  | "VALIDATE"
  | "WORK"
  | "USER_MESSAGE";

export interface Project {
  id: string;
  name: string;
  repo_url: string;
  default_branch: string;
  integration_branch: string | null;
  status: "active" | "paused";
  current_epic: string | null;
  last_activity: string;
  created_at: string;
  created_by: string | null;
  total_tasks: number;
  completed_tasks: number;
  failed_tasks: number;
  pr_url: string | null;
  pr_number: number | null;
}

export interface Message {
  id: string;
  conversation_id: string;
  role: "user" | "green" | "blue" | "system";
  content: string;
  created_at: string;
  triggers_task_id: string | null;
}

export interface CreateTaskInput {
  addressee: string;
  prompt: string;
  repo_url?: string;
  branch?: string;
  project_id?: string;
  task_type?: TaskType;
  triggered_by_task_id?: string;
  conversation_id?: string;
  created_by?: string;
}

export interface CreateMessageInput {
  conversation_id: string;
  role: "user" | "green" | "blue" | "system";
  content: string;
  triggers_task_id?: string;
}

/**
 * Database client for Supabase operations
 */
export class Database {
  private client: SupabaseClient;

  constructor(url: string, key: string) {
    this.client = createClient(url, key);
  }

  /**
   * Create a new task
   */
  async createTask(input: CreateTaskInput): Promise<Task> {
    const { data, error } = await this.client
      .from("tasks")
      .insert(input)
      .select()
      .single();

    if (error) {
      throw new Error(`Failed to create task: ${error.message}`);
    }

    return data as Task;
  }

  /**
   * Get a task by ID
   */
  async getTask(taskId: string): Promise<Task | null> {
    const { data, error } = await this.client
      .from("tasks")
      .select("*")
      .eq("id", taskId)
      .single();

    if (error) {
      if (error.code === "PGRST116") return null; // Not found
      throw new Error(`Failed to get task: ${error.message}`);
    }

    return data as Task;
  }

  /**
   * Get a project by ID
   */
  async getProject(projectId: string): Promise<Project | null> {
    const { data, error } = await this.client
      .from("projects")
      .select("*")
      .eq("id", projectId)
      .single();

    if (error) {
      if (error.code === "PGRST116") return null;
      throw new Error(`Failed to get project: ${error.message}`);
    }

    return data as Project;
  }

  /**
   * Update project status
   */
  async updateProjectStatus(
    projectId: string,
    status: "active" | "paused"
  ): Promise<void> {
    const { error } = await this.client
      .from("projects")
      .update({ status, last_activity: new Date().toISOString() })
      .eq("id", projectId);

    if (error) {
      throw new Error(`Failed to update project: ${error.message}`);
    }
  }

  /**
   * Create a new message
   */
  async createMessage(input: CreateMessageInput): Promise<Message> {
    const { data, error } = await this.client
      .from("messages")
      .insert(input)
      .select()
      .single();

    if (error) {
      throw new Error(`Failed to create message: ${error.message}`);
    }

    return data as Message;
  }

  /**
   * Get messages for a conversation
   */
  async getMessages(conversationId: string): Promise<Message[]> {
    const { data, error } = await this.client
      .from("messages")
      .select("*")
      .eq("conversation_id", conversationId)
      .order("created_at", { ascending: true });

    if (error) {
      throw new Error(`Failed to get messages: ${error.message}`);
    }

    return (data as Message[]) || [];
  }
}

/**
 * Create a database client from environment variables
 */
export function createDatabase(): Database {
  const url = process.env.SUPABASE_URL;
  const key = process.env.SUPABASE_KEY;

  if (!url || !key) {
    throw new Error("SUPABASE_URL and SUPABASE_KEY are required");
  }

  return new Database(url, key);
}
