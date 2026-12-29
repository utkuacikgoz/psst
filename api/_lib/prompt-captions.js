// The daily doodle prompt's English captions (1.0.14, owner pick 3A, 29 Dec 2026),
// in the order of Psst/Live/DailyPrompt.swift: a doodle link for someone new carries
// the number of the prompt it answers, and /p/CODE says "Utku drew you something:
// your breakfast." The site is English-only. Keep this list in step with the app:
// it only ever grows at the end (scripts/check_owner_decisions.py and
// api/_test/link-previews.test.js compare the two).

const PROMPT_CAPTIONS = [
  "your breakfast", "how today feels", "what's on your desk", "the view from your window",
  "the weather right now", "your favourite snack", "something that made you smile", "your lunch",
  "your dinner", "your drink right now", "the song in your head", "your mood as a cloud", "something green",
  "something round", "your favourite animal", "a plant near you", "something you can hear",
  "your dream holiday", "a place you miss", "your weekend plan", "something you're grateful for",
  "the last thing you bought", "your favourite fruit", "a tiny monster", "a robot", "a silly cat",
  "a happy dog", "the sky right now", "the moon", "your favourite dessert", "a house for a snail",
  "a hat for a frog", "your superpower", "what you'd cook for me", "a gift for me", "us as two shapes",
  "an underwater friend", "your happy place", "something cosy", "a flower", "a tree",
  "something in your bag", "your favourite mug", "the best sandwich", "your perfect pizza",
  "your morning in one line", "your evening", "a dream you had", "a rainy day", "a sunny day", "a snowman",
  "a party", "a rocket", "an alien saying hi", "today's to-do list", "something that smells nice",
  "your favourite game", "a book you like", "the best part of today", "a little thank-you",
];

// The caption for a prompt number from the server, or null for none or one this
// list doesn't know.
function promptCaption(number) {
  return Number.isInteger(number) && number >= 0 && number < PROMPT_CAPTIONS.length ? PROMPT_CAPTIONS[number] : null;
}

module.exports = { PROMPT_CAPTIONS, promptCaption };
