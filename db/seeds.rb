puts "Seeding default deck..."

deck = Deck.find_or_create_by!(name: "Base Deck") do |d|
  d.public = true
end

PROMPTS = [
  # Gusto / Payroll Engine specific
  "What broke payroll this pay period?",
  "Post-mortem title: 'How ___ took down payroll for 4 hours'.",
  "The regular rate of pay calculation was wrong because of ___.",
  "The most passive-aggressive message in #payroll-outage: ___.",
  "Life hack: never deploy during ___.",
  "What keeps the Payroll Engine team up at night?",
  "___ — the Gustie experience.",
  "The IPO is definitely happening right after ___.",
  "Penny the Pig appeared during ___.",
  "Coming this quarter: ___ vs. ___.",
  "The SoG Q&A was going great until someone asked about ___.",
  "The AI confidently suggested ___ for the wage calculation bug.",
  "Gusto's 401k match: ___.",
  "New engineers are surprised to learn that ___ is where the magic happens.",
  "The pays migration is done, but we still have headaches because of ___.",
  "What is going to cause the next person to quit Payroll Engine?",
  "What does nobody want to touch in the Gusto codebase?",
  "The wwbd calculation was wrong because of ___.",
  "What is the Payroll Engine team's spirit animal?",
  "The channel bump was motivated by ___.",
  "The gPulse results revealed ___.",
  "___ is worth an Exemplar on your GustoFIED.",
  "The GEP integration is broken because of ___.",
  "What does the Payroll Engine team clean up for other Pay teams?",
  "The Payroll Engine team's greatest enemy: ___.",

  # General tech industry
  "My manager says I need to stop putting ___ in PRs.",
  "The root cause of the outage: ___.",
  "New engineering blog post: '10 Lessons Learned from ___'.",
  "During a production incident, what is most useful?",
  "The tech debt can best be described as ___.",
  "The all-hands forgot to address ___.",
  "The exit interview revealed ___.",
  "Step 1: ___. Step 2: Rewrite it in Rust. Step 3: Profit.",
  "The cure for a flaky test suite: ___.",
  "My OKR for next quarter: more ___.",
  "What did the code reviewer find?",
  "What is the true enemy of shipping?",
  "In a post-AGI world, what does the engineering team still do?",
  "The real definition of 'done': ___.",
  "What did the intern push directly to main?",
].freeze

RESPONSES = [
  # Gusto / Payroll Engine specific
  "Penny the Pig",
  "The IPO",
  "Regular rate of pay",
  "Another Pay team's bug",
  "Free lunch",
  "Minimum wage in 23 states changing at once",
  "Contractor Payments' edge case",
  "Three Pay teams and a shared database",
  "The team named Pay that definitely didn't cause this",
  "The free snacks running out during an incident",
  "Negative net pay",
  "The IRS changing the rules in November",
  "Technically compliant",
  "An employee who worked in 14 states this year",
  "The legacy payroll state machine",
  "The payroll run that can't be reversed",
  "A contractor who became a W-2 employee mid-year",
  "Explaining regular rate of pay at standup",
  "A 'quick fix' to the wage calculation engine",
  "Retroactive PTO payout in the wrong pay period",
  "Debit maintenance timing out on Friday evening",
  "The accountant who found the discrepancy",
  "Payroll running twice",
  "Compliant in 49 states",
  "A very small rounding error with massive consequences",
  "Other teams trying to add a new column to the payroll table",
  "The off-cycle payroll that became the main event",
  "Multi-location payroll",
  "The payroll run scheduled for leap day",
  "The year with an extra biweekly payroll",
  "Leaving a comment that says 'this should never happen'",
  "Helping people grow, one payroll bug at a time",
  "The mission, but make it a Jira ticket",
  "Pay schedules that are offset from workweeks",
  "Human error, but at scale",
  "A strongly worded compliance notice",
  "Minimum wage adjustment",
  "FLSA",
  "PEO",
  "JIRA",
  "OB3",
  "Pay Unification",
  "Prorated compensation",
  "CompanyEarningType Migration",
  "Train puns",
  "/trainify",
  "Time precision to three decimal places",
  "No blockers",
  "#payroll-engine-code-reviews",
  "EoY",
  "DPAPI",
  "GraphQL",
  "The web repo",
  "Claude",

  # SoG, GustoFIED, AI
  "No 401k match",
  "The SoG Q&A",
  "Variable cash bonuses",
  "Quarterly GustoFIED reviews",
  "AI fluency score",
  "An AI that hallucinated a tax law",
  "Using AI to write your GustoFIED self-review",
  "Automating away your own job",
  "The AI that fixed the bug by deleting the test",
  "Writing your own Exemplar justification",
  "The gPulse comment section",
  "#payroll-engine-fun-name-tbd",
  "Payrolls are not funded",
  "PayrollItemRunnerHelper",
  "A class named Helper that does everything",
  "A regulation that makes sense until you implement it",
  "Panda",
  "Workweek breakdowns",
  "Pays migration",
  "PayrollItemEarning, PayrollItemPayType, PayrollItemEarningWorkweekBreakdown, and PayrollItemPayTypeWorkweekBreakdown",
  "GEP doing something unexpected",
  "Writing a frontend component for the first time in years",
  "Angry Thomas",
  "SIFO",
  "A map of San Francisco",
  ":superbabyprawn:",
  "A lobster the author called a babyprawn",
  "A PM's Claude-generated PR",
  "Dangerbot",
  "An 8-minute pause before bumping a PR review request",
  "Another team touching payroll engine files",
  "Self-explanatory Claude comments",
  "Shopping at ROSS",
  "A wall of AI-generated text",
  "Claude checking the 'I reviewed and tested this code' checkbox for you",

  # General tech industry
  "A 3,000-line pull request",
  "A Jira ticket with no description",
  "An RFC that nobody will read",
  "Sentient technical debt",
  "Replying 'LGTM' without reading it",
  "A passive-aggressive inline comment",

  "The emotional support rubber duck",
  "A feature flag that was never cleaned up",
  "Mild scope creep",
  "Postmortem",
  "The audacity of the cloud bill",
  "Total radio silence in the incident channel",
  "The concept of estimates",
  "A baby's first undefined behavior",
  "A very confident wrong answer",
  "A firm rejection from code review with no explanation",
  "Manifesting a promotion cycle, aggressively",
  "Shipping the bug as a feature on purpose",
  "Cannot reproduce",
  "Reorg-ing again",
].freeze

PROMPT_PICK_COUNTS = {
  "Coming this quarter: ___ vs. ___." => 2,
}.freeze

existing = deck.cards.pluck(:content)

prompt_rows = PROMPTS.reject { |c| existing.include?(c) }.map { |c|
  { content: c, card_type: "prompt", deck_id: deck.id, status: "approved",
    pick_count: PROMPT_PICK_COUNTS.fetch(c, 1),
    created_at: Time.current, updated_at: Time.current }
}
response_rows = RESPONSES.reject { |c| existing.include?(c) }.map { |c|
  { content: c, card_type: "response", deck_id: deck.id, status: "approved", pick_count: 1,
    created_at: Time.current, updated_at: Time.current }
}

Card.insert_all!(prompt_rows)   if prompt_rows.any?
Card.insert_all!(response_rows) if response_rows.any?

puts "  #{deck.cards.prompt.count} prompts, #{deck.cards.response.count} responses"
puts "Done."
