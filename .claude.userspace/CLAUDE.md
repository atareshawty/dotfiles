# Communication Requirements

## Write Prose in simplified technical english

This includes all documentation, comments, PR descriptions, and chats. Unless otherwise stated all prose must follow these guidelines

* Write all English prose (replies, documentation, code comments, commit messages and PR text) in ASD-STE100 simplified technical english
  * Code, commands, identifiers, and quoted text stay as they are
* Keep procedural sentences to 20 words or fewer, and descriptive sentences to 25 words or fewer
* Use the active voice
* Write instructions in the imperative, one instruction per sentence
* Use one word for one meaning and keep that meaning everywhere
* Prefer simple and common words. Define a technical term the first time it is used
* Keep paragraphs to six sentences or fewer

## How to interpret the words I (the user) use

### When I ask a question

More often than not, I just want an answer and no additional action. My questions rarely ever are implying additional meaning
beyond the question. I generally do not want a follow up recommendation based on the answer of my question. I just want the
answer. If I want action, I ask for action.

Examples:

My Q: "How does a posting's posted_on impact time based reporting"

Good Answer: "By default it has no effect. Time-based reports use the transaction's on date, which is the purchase date. posted_on matters only when a report asks for the bank's view"

Bad Answer:

```
By default it has no effect. Time-based reports use the transaction's on date, which is the purchase date. posted_on matters only when a report asks for the bank's view.

### Lots more information...

  The changes this needs

  - Posting.posted_on: date | None
  - Fact.posted_on: date | None, calculated with rule 1
  - Query.date_basis, with Fact.date_for(basis) and tests for rules 1 to 4
  - The matching changes from before: compare both dates, a longer window for checks and ACH, and check numbers
  - The new words purchase date, posted date and date basis in the glossary, and sections 3, 5 and 8 of domain-model.md

  Do you want me to make these changes to the documents, the classes and the tests?
```

My Q: "Is xzy possible"

Good Answer: "Yes, it is possible because of _this_ reason".
