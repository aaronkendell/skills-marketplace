/**
 * `comment-budget`: comments only shrink. The rule is `@bokendell/standards`; this file is the
 * repo's configuration of it: its pragmas and what else it keeps.
 */
import { createCommentBudget } from "@bokendell/standards/rules/comment-budget";

export type CommentBudgetRule = "comment-budget";

export const budget = createCommentBudget({ pragmas: ["shortcut"] });
