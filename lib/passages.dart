/// Short original stories with questions. The people in them are invented.
library;

import 'content/stories1.dart';
import 'content/stories2.dart';
import 'content/stories3.dart';
import 'content/stories4.dart';

class Passage {
  const Passage(this.title, this.text, this.questions);

  final String title;
  final String text;

  /// Prompt, choices split by | with the right one first, and why.
  final List<(String, String, String)> questions;
}

const passages = [
  // Level 1
  [
    Passage(
      'The lost boot',
      'Maya could not find her left boot. The match started in ten minutes. '
          'She looked under the bench and inside her bag. At last she saw her '
          'puppy, Biscuit, chewing something by the gate. It was the boot! It '
          'was a bit wet, but Maya laughed and put it on.',
      [
        (
          'What had Maya lost?',
          'Her left boot|Her right boot|Her bag|Her puppy',
          'The first sentence says it was her left boot.',
        ),
        (
          'Where was the boot?',
          'With the puppy by the gate|Under the bench|In her bag|In the car',
          'Biscuit was chewing it by the gate.',
        ),
        (
          'Why was the boot wet?',
          'The puppy had chewed it|It was raining|Maya washed it|It fell in a pond',
          'A chewing puppy makes things wet.',
        ),
        (
          'How did Maya feel at the end?',
          'Amused|Furious|Frightened|Bored',
          'She laughed.',
        ),
      ],
    ),
    Passage(
      'Rainy practice',
      'It rained all morning, and the pitch turned to mud. Coach Green asked '
          'the team if they wanted to go home. "No!" they shouted. They slid, '
          'splashed and giggled for an hour. When Leo got home, his dad could '
          'only see two eyes and a grin.',
      [
        (
          'What was the pitch like?',
          'Muddy|Dry|Icy|Sandy',
          'The rain turned it to mud.',
        ),
        (
          'What did the team want to do?',
          'Keep playing|Go home|Have lunch|Play indoors',
          'They shouted "No!" to going home.',
        ),
        (
          'How long did they play in the mud?',
          'An hour|All day|Ten minutes|All week',
          'They played for an hour.',
        ),
        (
          'Why could Dad only see eyes and a grin?',
          'Leo was covered in mud|It was dark|Leo wore a mask|Dad had lost his glasses',
          'The rest of Leo was hidden by mud.',
        ),
      ],
    ),
    Passage(
      'The new player',
      'On Saturday a new boy called Omar stood by the fence. He held his '
          'boots and did not say a word. Ella kicked the ball gently towards '
          'him. Omar stopped it, flicked it up and passed it back. "Wow!" said '
          'Ella. "You are on my side."',
      [
        (
          'Where did Omar stand?',
          'By the fence|In the goal|On the bench|By the door',
          'The first sentence says by the fence.',
        ),
        (
          'Why do you think Omar was quiet?',
          'He felt shy because he was new|He was cross with Ella|He had a sore throat|He disliked football',
          'New people often feel shy.',
        ),
        (
          'What did Ella do to help?',
          'Kicked the ball to him|Gave him boots|Told the coach|Walked away',
          'She invited him in by passing.',
        ),
        (
          'What did Ella think of Omar\'s skill?',
          'She was impressed|She was worried|She did not notice|She thought it was poor',
          'She said "Wow!"',
        ),
      ],
    ),
    ...stories1,
  ],
  // Level 2
  [
    Passage(
      'The penalty',
      'The score was level and only one minute remained. Priya placed the ball '
          'on the spot. Her legs felt like jelly and the crowd had fallen '
          'silent. She remembered what her grandmother always said: "Breathe '
          'out, then choose your corner and do not change your mind." Priya '
          'breathed out. The net rippled before the keeper had even moved.',
      [
        (
          'What does "her legs felt like jelly" tell us?',
          'She was very nervous|She had eaten jelly|She was cold|She had hurt her knees',
          'Wobbly legs are a sign of nerves.',
        ),
        (
          'Whose advice did Priya remember?',
          "Her grandmother's|Her coach's|The keeper's|Her dad's",
          'It says her grandmother always said it.',
        ),
        (
          'What happened when Priya kicked?',
          'She scored|The keeper saved it|She missed|The whistle blew first',
          'The net rippled.',
        ),
        (
          'Which word is closest to "remained" here?',
          'was left|was lost|was added|was played',
          'One minute was left.',
        ),
      ],
    ),
    Passage(
      'The old scarf',
      'Grandad kept a faded red scarf in a drawer. It was frayed at both ends '
          'and smelled of peppermint. Jack wanted to buy him a smart new one. '
          '"No thank you," said Grandad softly. "Your gran knitted this for my '
          'first cup final." Jack folded the scarf carefully and put it back.',
      [
        (
          'What does "frayed" mean here?',
          'Worn, with loose threads|Brand new|Very bright|Soaking wet',
          'Old wool comes apart at the ends.',
        ),
        (
          'Why does Grandad keep the scarf?',
          'Gran made it for a special day|It was expensive|It is the only warm one|Jack gave it to him',
          'It reminds him of Gran and his first cup final.',
        ),
        (
          'What did Jack want to do?',
          'Buy a new scarf|Wear the old one|Throw it away|Knit one himself',
          'He wanted to buy a smart new one.',
        ),
        (
          'How did Jack\'s feelings change?',
          'He saw the old scarf was precious|He became angry with Grandad|He wanted the scarf more|He did not care',
          'He folded it carefully.',
        ),
      ],
    ),
    Passage(
      'Early start',
      'While the rest of the street was still asleep, Sofia was in the garden '
          'with a ball and an upturned crate. Left foot, right foot, then left '
          'again. On Monday she had managed seven kick-ups. By Friday she had '
          'reached forty-two. Nobody had made her practise; she simply could '
          'not stop until she beat yesterday.',
      [
        (
          'When did Sofia practise?',
          'Early in the morning|Late at night|After school|At lunchtime',
          'The street was still asleep and it was an early start.',
        ),
        (
          'How many more kick-ups could she do on Friday than Monday?',
          '35|42|7|49',
          '42 − 7 = 35.',
        ),
        (
          'What made Sofia practise?',
          'She wanted to beat her own score|Her parents told her to|A coach was watching|She had a bet',
          'She could not stop until she beat yesterday.',
        ),
        (
          'Which word best describes Sofia?',
          'determined|lazy|forgetful|timid',
          'She kept going by her own choice.',
        ),
      ],
    ),
    ...stories2,
  ],
  // Level 3
  [
    Passage(
      'The groundskeeper',
      'Long before the turnstiles opened, Mr Osei walked the length of the '
          'pitch, pausing now and then to kneel and press his palm against the '
          'grass. Thousands would cheer the players that afternoon; not one '
          'would think of him. He did not mind. When the captain\'s pass rolled '
          'perfectly true across forty metres of turf, Mr Osei allowed himself '
          'the smallest of smiles.',
      [
        (
          'Why did Mr Osei press his palm on the grass?',
          'To check the condition of the pitch|To rest his back|To find something he dropped|To stretch before playing',
          'Looking after the pitch is his job.',
        ),
        (
          'What does "He did not mind" refer to?',
          'Not being noticed by the crowd|The early start|The noise of the fans|Losing the match',
          'No one would think of him.',
        ),
        (
          'Why did he smile?',
          'His careful work had paid off|His team had scored|The captain waved to him|The crowd cheered him',
          'The ball rolled true because the pitch was good.',
        ),
        (
          'Which word is closest in meaning to "true" here?',
          'straight|honest|real|loyal',
          'The ball went straight, without bobbling.',
        ),
      ],
    ),
    Passage(
      'Two captains',
      'Ravi led with noise. He clapped, pointed and roared until his voice '
          'cracked. Hana, captain of the other side, hardly spoke at all. '
          'Instead, when her defender slipped and gave away a goal, she jogged '
          'over, helped him up and tapped him twice on the shoulder. He did '
          'not make another mistake all afternoon.',
      [
        (
          'How did Ravi lead?',
          'Loudly and with gestures|Quietly|By staying away|By scoring every goal',
          'He clapped, pointed and roared.',
        ),
        (
          'What did Hana do after the mistake?',
          'Encouraged the defender|Shouted at him|Asked for him to be taken off|Ignored him',
          'She helped him up and tapped his shoulder.',
        ),
        (
          'What does the last sentence suggest?',
          'Her kindness gave him confidence|He stopped playing|The match was very short|Ravi spoke to him',
          'He played without errors after her support.',
        ),
        (
          'What is the main idea of the story?',
          'There is more than one way to lead|Quiet people cannot be captains|Shouting always works|Defenders make most mistakes',
          'It compares two very different captains.',
        ),
      ],
    ),
    Passage(
      'Floodlights',
      'Before floodlights were common, winter matches often had to kick off '
          'soon after lunch, or the players would finish in darkness. Many '
          'supporters were still at work at that hour. Once clubs installed '
          'tall lamps around their grounds, games could be played in the '
          'evening. Crowds grew, and so did the money that clubs earned from '
          'tickets.',
      [
        (
          'Why did winter matches start early?',
          'It got dark early|It was too cold at night|Players had jobs|Tickets were cheaper',
          'Without lights they would finish in darkness.',
        ),
        (
          'Why could many fans not attend?',
          'They were at work|They lived too far away|There were no tickets|They disliked winter',
          'Supporters were still working.',
        ),
        (
          'What was one result of floodlights?',
          'Clubs earned more money|Matches became shorter|Crowds got smaller|Winter games stopped',
          'Bigger crowds bought more tickets.',
        ),
        (
          'What kind of writing is this?',
          'An explanation of facts|A poem|A made-up adventure|A set of instructions',
          'It explains how something changed.',
        ),
      ],
    ),
    ...stories3,
  ],
  // Level 4
  [
    Passage(
      'The substitute',
      'For eleven weeks Theo had warmed the bench, and for eleven weeks he had '
          'insisted, to anyone who asked, that it did not bother him in the '
          'slightest. He carried the water bottles with exaggerated '
          'cheerfulness. So when the coach finally turned and said his name, '
          'Theo was astonished to discover that his hands were shaking too '
          'much to tie his laces. Amir, the player he was replacing, knelt '
          'down without a word and tied them for him.',
      [
        (
          'What had Theo really felt about being a substitute?',
          'He cared far more than he admitted|He was glad to rest|He did not mind at all|He wanted to give up football',
          'His shaking hands give him away.',
        ),
        (
          'What does "warmed the bench" mean?',
          'Sat waiting as a substitute|Heated the seat for others|Trained very hard|Cleaned the changing room',
          'It is a phrase for not being picked.',
        ),
        (
          'Why is the word "exaggerated" important?',
          'It suggests his cheerfulness was partly an act|It shows he was very happy|It means he shouted|It shows the bottles were heavy',
          'Over-doing it hints at hiding feelings.',
        ),
        (
          'What does Amir\'s action show?',
          'He is generous even while being taken off|He is in a hurry to leave|He thinks Theo is careless|He wants to stay on',
          'He helps his replacement without being asked.',
        ),
      ],
    ),
    Passage(
      'Marginal gains',
      'Modern clubs study details that earlier generations would have laughed '
          'at: how long players sleep, when they eat, even the temperature of '
          'the bus. No single change wins a match. Yet a team that improves a '
          'hundred tiny things by a fraction may find, over a long season, '
          'that the fractions have become points. Critics argue that this '
          'drains the joy from the game. Supporters of the method reply that '
          'there is nothing joyful about pulling a muscle.',
      [
        (
          'What is the main point of the passage?',
          'Many small improvements can add up|Sleep is the only thing that matters|Old methods were better|Buses should be warmer',
          'A hundred tiny things become points.',
        ),
        (
          'What do critics say?',
          'The method takes the fun out of football|The method costs too much|Players sleep too long|It causes injuries',
          'They say it drains the joy.',
        ),
        (
          'What does "drains" mean here?',
          'takes away|pours out water|adds to|cleans',
          'The joy is slowly removed.',
        ),
        (
          'Why is pulling a muscle mentioned?',
          'To argue that the method helps prevent injury|To show football is dangerous and pointless|To explain how buses work|To agree with the critics',
          'It is their reply: injuries are no fun either.',
        ),
      ],
    ),
    Passage(
      'The last season',
      'The stadium would be flattened in June. Old Mrs Adeyemi had sold '
          'programmes at its north gate for thirty-one years, through fog, '
          'relegation and one memorable plague of wasps. On the final day she '
          'did not call out as usual. People queued anyway, and many of them, '
          'it turned out, had no interest in a programme. They only wanted to '
          'shake her hand.',
      [
        (
          'What was going to happen to the stadium?',
          'It would be knocked down|It would be painted|It would be made bigger|It would be sold as it was',
          '"Flattened" means knocked down.',
        ),
        (
          'Why might Mrs Adeyemi have been quiet?',
          'She felt sad that it was ending|She had nothing to sell|She was told to be silent|She disliked the crowd',
          'It was her last day after many years.',
        ),
        (
          'Why did people queue?',
          'To thank her and say goodbye|To get cheaper programmes|To buy match tickets|To complain',
          'Many only wanted to shake her hand.',
        ),
        (
          'What do the fog, relegation and wasps show?',
          'She kept coming through good times and bad|The stadium was unsafe|She disliked her job|The club always lost',
          'She stayed through every kind of difficulty.',
        ),
      ],
    ),
    ...stories4,
  ],
];
