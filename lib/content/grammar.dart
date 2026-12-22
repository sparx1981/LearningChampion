/// More grammar: prompt, choices split by | with the right one first, and why.
library;

const _plural = 'Just add s: no apostrophe is needed.';
const _past = 'It happened in the past.';
const _start = 'Sentences and names start with capital letters.';

const grammar1 = [
  (
    'I can ___ the whistle.',
    'hear|here|hare|her',
    '"Hear" is what your ears do.',
  ),
  ('Come over ___ and sit down.', 'here|hear|her|hair', '"Here" is a place.'),
  ('We won by ___ goals.', 'two|to|too|tow', '"Two" is the number 2.'),
  (
    'My boots are ___ than yours.',
    'bigger|biggest|more bigger|big',
    'Comparing two things uses "-er".',
  ),
  (
    'She is the ___ player in the team.',
    'fastest|faster|most fast|more fastest',
    'Comparing many uses "-est".',
  ),
  (
    'He ___ to school every day.',
    'walks|walk|walking|were walking',
    '"He" takes the s ending.',
  ),
  (
    'They ___ happy with the result.',
    'are|is|am|be',
    '"They" goes with "are".',
  ),
  ('I ___ my breakfast an hour ago.', 'ate|eat|eated|eaten', _past),
  ('The boy ___ over the fence yesterday.', 'jumped|jumps|jump|jumping', _past),
  (
    'We ___ a great game on Sunday.',
    'saw|seen|seed|see',
    '"We saw" is correct.',
  ),
  ('Can I have ___ apple?', 'an|a|and|am', 'Use "an" before a vowel sound.'),
  ('There are three ___ on the bench.', "bags|bag's|bags'|bag", _plural),
  (
    'One child, two ___.',
    "children|childs|childrens|child's",
    '"Children" is already plural.',
  ),
  ('One foot, two ___.', "feet|foots|feets|footes", '"Feet" is the plural.'),
  (
    'Which word is a verb?\n"The fans sing loudly."',
    'sing|fans|loudly|The',
    'Singing is an action.',
  ),
  (
    'Which word is a noun?\n"Run to the gate now."',
    'gate|Run|to|now',
    'A gate is a thing.',
  ),
  (
    'Which word is an adjective?\n"We drank cold water."',
    'cold|drank|water|We',
    '"Cold" describes the water.',
  ),
  (
    'Which sentence is an exclamation?',
    'What a goal that was|Did you score|Pass the ball|The goal is big',
    'It shows strong feeling.',
  ),
  (
    'Which sentence is a command?',
    'Tie your laces.|Are your laces tied?|My laces are tied.|What long laces!',
    'It tells someone to do something.',
  ),
  (
    'Which is written correctly?',
    'My friend Tom lives in York.|my friend Tom lives in York.|My friend tom lives in York.|My friend Tom lives in york.',
    _start,
  ),
  (
    'Which is written correctly?',
    'Can we play now?|Can we play now.|can we play now?|Can we play now!.',
    'A question ends with a question mark.',
  ),
  (
    'Which joining word fits?\n"I like football ___ I like tennis."',
    'and|but not|or else|because of',
    '"And" adds one idea to another.',
  ),
  (
    "Which is short for \"do not\"?",
    "don't|do'nt|dont'|doo'nt",
    'The apostrophe replaces the missing o.',
  ),
  (
    "Which is short for \"I am\"?",
    "I'm|Im'|I'am|Iam",
    'The apostrophe replaces the a.',
  ),
  ('The cat sat ___ the chair.', 'on|of|off of|to', '"On" shows where.'),
];

const grammar2 = [
  (
    'I should ___ brought my gloves.',
    'have|of|off|has',
    '"Should have", never "should of".',
  ),
  (
    'Neither boot ___ clean.',
    'is|are|were being|be',
    '"Neither boot" is singular.',
  ),
  (
    'She ran ___ than her brother.',
    'more quickly|quicklier|most quickly|quickliest',
    'Compare adverbs with "more".',
  ),
  (
    'He played ___ today.',
    'well|good|goodly|wellest',
    '"Well" describes how you do something.',
  ),
  (
    '___ coming to the match?',
    "Who's|Whose|Whos'|Who'se",
    '"Who\'s" means "who is".',
  ),
  (
    '___ your favourite team?',
    "What's|Whats'|What'is|Watts",
    '"What\'s" means "what is".',
  ),
  (
    'The ___ boots were muddy. (two girls)',
    "girls'|girl's|girls|girls's",
    'Plural owners: apostrophe after s.',
  ),
  (
    'The ___ changing room is here. (men)',
    "men's|mens'|mens|men",
    '"Men" is plural without s, so add apostrophe s.',
  ),
  (
    'I have been practising ___ Monday.',
    'since|for|from of|during',
    '"Since" is used with a starting point.',
  ),
  (
    'We have trained ___ three weeks.',
    'for|since|from|at',
    '"For" is used with a length of time.',
  ),
  (
    'Put your kit ___ the bag.',
    'into|onto of|in to of|off',
    '"Into" shows movement inside.',
  ),
  (
    'We will play ___ it snows.',
    'unless|because|so|and',
    '"Unless" means "if not".',
  ),
  (
    '___ it was late, we carried on.',
    'Although|Because|So|Or',
    '"Although" shows a surprising contrast.',
  ),
  (
    'Wash your hands ___ you eat.',
    'before|but|or|although',
    '"Before" tells you the order.',
  ),
  (
    'Which word is an adverb?\n"She spoke softly."',
    'softly|spoke|She|and',
    'It tells how she spoke.',
  ),
  (
    'Which word is a conjunction?\n"I left because I was tired."',
    'because|left|tired|was',
    'It joins two parts.',
  ),
  (
    'Which word is a pronoun?\n"The bag is hers."',
    'hers|bag|is|The',
    'It stands for "her bag".',
  ),
  (
    'Which is an expanded noun phrase?',
    'the tall keeper with red gloves|ran very fast|and then we left|quickly and quietly',
    'A noun with extra detail.',
  ),
  (
    'Which is punctuated correctly?',
    '"Where are we playing?" asked Jo.|"Where are we playing"? asked Jo.|Where are we playing? "asked Jo."|"Where are we playing? asked Jo."',
    'The question mark stays inside the speech marks.',
  ),
  (
    'Which is punctuated correctly?',
    'Before the game, we stretched.|Before, the game we stretched.|Before the game we, stretched.|Before the, game we stretched.',
    'A comma follows the opening phrase.',
  ),
  (
    'Which sentence is in the past tense?',
    'We lost the match.|We are losing.|We will lose.|We lose often.',
    _past,
  ),
  (
    'Which sentence is in the future tense?',
    'I will score next week.|I scored last week.|I am scoring.|I score on Fridays.',
    '"Will" points to the future.',
  ),
  (
    'Which prefix makes "possible" mean the opposite?',
    'im|un|dis|mis',
    '"Impossible" means not possible.',
  ),
  (
    'Which prefix makes "appear" mean the opposite?',
    'dis|im|in|non',
    '"Disappear" is the opposite.',
  ),
  (
    'Which suffix turns "care" into "without care"?',
    'less|ful|ness|ly',
    '"Careless" means without care.',
  ),
  (
    'Which word is in the same family as "act"?',
    'actor|ache|acorn|across',
    '"Actor" is built on "act".',
  ),
];

const grammar3 = [
  (
    'The team ___ I support wear green.',
    'that|who it|whose|what',
    'A relative pronoun links back to "team".',
  ),
  (
    'The town ___ I was born has two clubs.',
    'where|which|who|when',
    '"Where" refers to a place.',
  ),
  (
    'There is the player ___ goal won the cup.',
    "whose|who's|who|whom",
    '"Whose" shows belonging.',
  ),
  ('I wish I ___ taller.', 'were|am|be|will be', 'Formal wishes use "were".'),
  (
    'She ___ for an hour when it started to rain.',
    'had been training|has trained|is training|trains',
    'It was going on before another past event.',
  ),
  (
    '___ you finished your drink yet?',
    'Have|Has|Did you have|Are',
    '"Have you finished" is correct.',
  ),
  (
    'The number of fans ___ grown.',
    'has|have|are|were',
    '"The number" is singular.',
  ),
  (
    'Which pair are synonyms?',
    'brave and bold|brave and timid|fast and slow|near and far',
    'Synonyms mean nearly the same.',
  ),
  (
    'Which pair are antonyms?',
    'ancient and modern|happy and glad|begin and start|big and huge',
    'Antonyms are opposites.',
  ),
  (
    'Which pair are homophones?',
    'stair and stare|cat and dog|run and ran|big and bigger',
    'They sound the same but differ in meaning.',
  ),
  (
    'Which word is a modal verb?\n"We should leave early."',
    'should|leave|early|We',
    'Modal verbs show how likely or necessary.',
  ),
  (
    'Which word is a preposition?\n"She stood behind the goal."',
    'behind|stood|goal|She',
    'It shows position.',
  ),
  (
    'Which word is a relative pronoun?\n"The boy who won smiled."',
    'who|boy|won|smiled',
    'It links back to "boy".',
  ),
  (
    'Which word is an abstract noun?',
    'courage|trophy|whistle|boot',
    'You cannot touch courage.',
  ),
  (
    'Which word is a collective noun?',
    'squad|player|goal|pitch',
    'It names a group.',
  ),
  (
    'Which uses a hyphen correctly?',
    'a well-known player|a well known-player|a-well known player|a well known player-',
    'The hyphen joins words that describe together.',
  ),
  (
    'Which uses brackets correctly?',
    'Sam (our keeper) is ill.|Sam (our keeper is) ill.|(Sam our) keeper is ill.|Sam our (keeper is ill).',
    'Brackets hold extra information you could remove.',
  ),
  (
    'Which uses dashes correctly?',
    'The final – my first – was superb.|The final – my first was – superb.|The – final my first – was superb.|The final my – first was – superb.',
    'A pair of dashes marks an aside.',
  ),
  (
    'Which is punctuated correctly?',
    "It's the club's centenary.|Its the club's centenary.|It's the clubs centenary.|Its' the club's centenary.",
    '"It is" and one club owning.',
  ),
  (
    'Which is punctuated correctly?',
    'However, we lost.|However we, lost.|How ever, we lost.|However we lost,.',
    'A comma follows "however" at the start.',
  ),
  (
    'Which sentence has a relative clause?',
    'The ball, which was new, burst.|The new ball burst.|The ball burst loudly.|The ball burst and we laughed.',
    '"Which was new" adds information.',
  ),
  (
    'Which sentence is a question tag?',
    "You're playing, aren't you?|Are you playing today?|You are playing.|Play today!",
    'A short question is added at the end.',
  ),
  (
    'Which prefix means "again"?',
    're|pre|sub|anti',
    '"Replay" means play again.',
  ),
  (
    'Which prefix means "before"?',
    'pre|re|inter|post',
    '"Preview" means view before.',
  ),
  (
    'Which suffix turns "kind" into a noun?',
    'ness|ly|er|est',
    '"Kindness" is a noun.',
  ),
];

const grammar4 = [
  (
    'Had I known, I ___ come sooner.',
    'would have|would of|will have|had',
    '"Would have" matches "had I known".',
  ),
  (
    'It is vital that he ___ on time.',
    'be|is being|will been|being',
    'The formal subjunctive uses "be".',
  ),
  (
    'To ___ did you give the ball?',
    'whom|who|whose|which one',
    'After "to", use "whom".',
  ),
  (
    'My friend and ___ were selected.',
    'I|me|myself|us',
    'It is the subject: "I was selected".',
  ),
  (
    'The jury of fans ___ made its choice.',
    'has|have|were|are',
    '"Its" shows the group is singular.',
  ),
  (
    '___ the rain, the match went ahead.',
    'Despite|Although|However|Because',
    '"Despite" is followed by a noun.',
  ),
  (
    'Which sentence is in the passive voice?',
    'The cup was lifted by the captain.|The captain lifted the cup.|The captain was proud.|The crowd had sung.',
    'The cup has the action done to it.',
  ),
  (
    'Which sentence is in the passive voice?',
    'The window has been broken.|Someone has broken the window.|He has broken it.|The wind was strong.',
    'The doer is not the subject.',
  ),
  (
    'Which is the object?\n"The striker kicked the ball."',
    'the ball|The striker|kicked|striker',
    'The object receives the action.',
  ),
  (
    'Which word is a subordinating conjunction?\n"We stayed until it ended."',
    'until|stayed|ended|We',
    'It starts a subordinate clause.',
  ),
  (
    'Which word is a coordinating conjunction?',
    'but|because|although|when',
    '"But" joins equal clauses.',
  ),
  (
    'Which part is the subordinate clause?\n"If you train, you improve."',
    'If you train|you improve|improve|you',
    'It cannot stand alone.',
  ),
  (
    'Which is most formal?',
    'Please refrain from shouting.|Stop yelling, will you?|Pipe down!|No shouting, yeah?',
    'Formal language is polite and precise.',
  ),
  (
    'Which is Standard English?',
    'We were waiting.|We was waiting.|We was been waiting.|Us were waiting.',
    '"We were" is standard.',
  ),
  (
    'Which is Standard English?',
    "I didn't do anything.|I didn't do nothing.|I never done nothing.|I ain't done nothing.",
    'Avoid double negatives.',
  ),
  (
    'Which uses a semi-colon correctly?',
    'I love matches; I hate fog.|I love; matches I hate fog.|I love matches; and.|I; love matches I hate fog.',
    'Two full sentences are joined.',
  ),
  (
    'Which uses a colon correctly?',
    'There was one problem: the fog.|There was: one problem the fog.|There: was one problem the fog.|There was one: problem the fog.',
    'The colon introduces an explanation.',
  ),
  (
    'Which avoids ambiguity?',
    'a man-eating shark|a man eating shark|a man eating-shark|a-man eating shark',
    'The hyphen shows the shark eats people.',
  ),
  (
    'Which comma changes the meaning to speaking TO Grandma?',
    "Let's eat, Grandma.|Let's eat Grandma.|Let's, eat Grandma.|Lets eat Grandma.",
    'The comma shows who is being spoken to.',
  ),
  (
    'Which is punctuated correctly?',
    "The children's kit is here.|The childrens' kit is here.|The childrens kit is here.|The childr'ens kit is here.",
    '"Children" is plural without s.',
  ),
  (
    'Which sentence uses a modal to give advice?',
    'You ought to rest.|You rested.|You are resting.|You rest daily.',
    '"Ought to" advises.',
  ),
  (
    'Which word is an adverb of possibility?',
    'perhaps|quickly|yesterday|outside',
    'It says how likely something is.',
  ),
  (
    'Which links these two sentences best?\n"It was cold. ___, we played."',
    'Nevertheless|Therefore|For example|Similarly',
    'It shows a contrast.',
  ),
  (
    'Which links these two sentences best?\n"He trained daily. ___, he improved."',
    'Consequently|However|On the other hand|Meanwhile',
    'It shows a result.',
  ),
  (
    'Which root means "far"?',
    'tele|auto|micro|bio',
    '"Television" shows things from far away.',
  ),
];
