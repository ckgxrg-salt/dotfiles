import {
  type AssistantMessage,
  type Context,
  contentText,
  uuidv7,
} from "@earendil-works/pi-ai";
import {
  BorderedLoader,
  convertToLlm,
  type ExtensionAPI,
  type ExtensionCommandContext,
  serializeConversation,
  type SessionInfo,
  SessionManager,
  SessionSelectorComponent,
} from "@earendil-works/pi-coding-agent";

const SYSTEM_PROMPT = `You are a context transfer assistant. Given a conversation history
and the user's transfer goal, generate a prompt that preserves
the relevant context from the conversation.

Include decisions, findings, preferences, relevant files, or
relationships where applicable. Let the user's goal determine
what information is worth preserving.

Do not invent tasks. Output only the prompt itself, without
any preamble or additional commentary.`;

const HANDOFF_EXTRA = `The receiving session is a new session with no prior conversation
history. Make the prompt self-contained so that the conversation
can continue without referring back to the original session.`;

const TRANSFER_EXTRA = `The receiving session is an existing session that may already
have extensive conversation history. Present the transferred
information as supplementary context rather than a replacement
for the receiving session's existing context.

Do not make assumptions about what the receiving session
already knows.`;

type SessionLoader = ConstructorParameters<typeof SessionSelectorComponent>[0];

function selectTarget(ctx: ExtensionCommandContext) {
  const manager = ctx.sessionManager;
  const currentId = manager.getSessionId();
  const sessionDir =
    manager instanceof SessionManager
      ? manager.getCustomSessionDir()
      : undefined;
  const isTarget = (session: SessionInfo) => session.id !== currentId;

  // The selector also allows choosing a session while results are streaming in.
  const load =
    (scope: "current" | "all"): SessionLoader =>
    async (onProgress, signal) => {
      const progress: typeof onProgress = (loaded, total, partial) =>
        onProgress?.(loaded, total, partial?.filter(isTarget));
      const sessions =
        scope === "current"
          ? await SessionManager.list(ctx.cwd, sessionDir, progress, signal)
          : await SessionManager.listAll(sessionDir, progress, signal);
      return sessions.filter(isTarget);
    };

  return ctx.ui.custom<string | undefined>(
    (tui, _theme, keybindings, done) => {
      const cancel = () => done(undefined);
      const selector = new SessionSelectorComponent(
        load("current"),
        load("all"),
        done,
        cancel,
        cancel,
        () => tui.requestRender(),
        { keybindings },
        manager.getSessionFile(),
      );
      // Unlike /resume, this picker is only for selecting a destination.
      selector.getSessionList().onDeleteSession = undefined;
      return selector;
    },
    { blocked: { kind: "question", message: "Select a target session" } },
  );
}

export default function (pi: ExtensionAPI) {
  for (const command of ["handoff", "transfer"] as const) {
    pi.registerCommand(command, {
      description:
        command === "handoff"
          ? "Transfer context to a new focused session"
          : "Transfer context to another existing session",
      handler: async (args, ctx) => {
        if (ctx.mode !== "tui") {
          ctx.ui.notify(`/${command} requires interactive mode`, "error");
          return;
        }

        const model = ctx.model;
        if (!model) {
          ctx.ui.notify("No model selected", "error");
          return;
        }

        const goal = args.trim();
        if (!goal) {
          ctx.ui.notify(`Usage: /${command} <goal>`, "error");
          return;
        }

        // Let Pi apply compaction and context edits to the active branch.
        const { messages } = ctx.sessionManager.buildSessionProjection();
        const history = serializeConversation(convertToLlm(messages));
        if (!history.trim()) {
          ctx.ui.notify("No conversation to summarise", "error");
          return;
        }

        let target: string | undefined;
        if (command === "transfer") {
          target = await selectTarget(ctx);
          if (!target) return;
        }

        const extra = command === "handoff" ? HANDOFF_EXTRA : TRANSFER_EXTRA;
        const request: Context = {
          systemPrompt: `${SYSTEM_PROMPT}\n\n${extra}`,
          messages: [
            {
              role: "user",
              content: `## Conversation History\n\n${history}\n\n## User's Transfer Goal\n\n${goal}`,
              timestamp: Date.now(),
            },
          ],
        };

        const response = await ctx.ui.custom<AssistantMessage | undefined>(
          (tui, theme, _kb, done) => {
            const loader = new BorderedLoader(tui, theme, "Summarising...");
            loader.onAbort = () => done(undefined);

            ctx.modelRegistry
              .complete(model, request, {
                signal: loader.signal,
                cacheRetention: "none",
                sessionId: uuidv7(),
              })
              .then(done)
              .catch((error) => {
                if (!loader.signal.aborted) {
                  ctx.ui.notify(`Summary generation failed: ${error}`, "error");
                }
                done(undefined);
              });

            return loader;
          },
        );

        if (!response || response.stopReason === "aborted") return;
        if (response.stopReason === "error") {
          ctx.ui.notify(
            response.errorMessage ?? "Summary generation failed",
            "error",
          );
          return;
        }

        const summary = contentText(response.content, "\n").trim();
        if (!summary) {
          ctx.ui.notify("The model returned an empty summary", "error");
          return;
        }

        const editedPrompt = await ctx.ui.editor(
          "Edit summarised prompt",
          summary,
        );
        if (!editedPrompt?.trim()) return;

        // Only the replacement context remains valid after switching sessions.
        const withSession = async ({ ui }: ExtensionCommandContext) => {
          const draft = ui.getEditorText();
          ui.setEditorText(
            draft ? `${draft}\n\n${editedPrompt}` : editedPrompt,
          );
          ui.notify("Submit when ready.", "info");
        };
        const result = target
          ? await ctx.switchSession(target, { withSession })
          : await ctx.newSession({
              parentSession: ctx.sessionManager.getSessionFile(),
              withSession,
            });

        if (result.cancelled) {
          ctx.ui.notify("Session switch cancelled", "info");
        }
      },
    });
  }
}
