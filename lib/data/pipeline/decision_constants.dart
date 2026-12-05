/// The one question asked of the decision model, and its fixed choices.
/// Worded to match the persona's Ping / Hold / Never rules (see persona_builder.dart):
/// with generic wording the model dismissed things the persona said to Hold.
const decisionQuestion =
    "Which of this person's rules does this notification fall under?";

/// Choice key -> description sent as the question criteria.
const decisionChoices = {
  'show_now':
      'Matches a Ping rule, or is clearly urgent and personal: interrupt now.',
  'digest': 'Matches a Hold rule, or is unclear: keep it for the digest to read later.',
  'dismiss': 'Matches a Never rule: remove it.',
};

/// Below this confidence the verdict falls back to digest (never dismiss).
const confidenceThreshold = 0.6;

/// Notification.category values that always show, without asking the model.
const alwaysShowCategories = {
  'call',
  'msg',
  'alarm',
  'reminder',
  'event',
  'navigation',
};
