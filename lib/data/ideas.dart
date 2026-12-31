import '../models/idea.dart';
import '../models/idea_category.dart';

/// The teaching ideas from section 10 of the brief, with the corrections
/// listed in docs/IDEAS-CHECK.md.
///
/// Still to add: ideas 15 to 100. The brief was cut off partway through
/// idea 15 when it was pasted, and no idea is made up here.
const List<Idea> ideas = [
  Idea(
    number: 1,
    category: IdeaCategory.calmClassroom,
    title: 'Greet at the door',
    tryLine: 'Greet each student by name as they walk in.',
    why: 'Greetings at the door raised time on task and cut disruption.',
    source: 'Cook et al., 2018',
    picture: 'Open door with morning light on the floor',
  ),
  Idea(
    number: 2,
    category: IdeaCategory.calmClassroom,
    title: 'See it early',
    tryLine: 'Scan the room often. Use a look before words.',
    why: 'Calm classes came from what teachers did before trouble began.',
    source: 'Kounin, 1970',
    picture: 'Lighthouse beam over rows of desks',
  ),
  Idea(
    number: 3,
    category: IdeaCategory.calmClassroom,
    title: 'Teach the routine',
    tryLine: 'Practise one routine until it runs by itself.',
    why: 'Strong managers taught routines from the first day.',
    source: 'Emmer et al., 1980',
    picture: 'Footprints on a looping path',
  ),
  Idea(
    number: 4,
    category: IdeaCategory.calmClassroom,
    title: 'Correct quietly',
    tryLine: 'Give the next correction so only that student hears it.',
    why: 'Quiet corrections reduced disruption more than loud ones.',
    source: 'O\'Leary et al., 1970',
    picture: 'Small speech shape beside a big empty one',
  ),
  Idea(
    number: 5,
    category: IdeaCategory.calmClassroom,
    title: 'Name the good',
    tryLine: 'Say exactly what the student did well.',
    why: 'Praise works best when it is specific, earned and sincere.',
    source: 'Brophy, 1981',
    picture: 'Magnifying glass over a shining page',
  ),
  Idea(
    number: 6,
    category: IdeaCategory.calmClassroom,
    title: 'Few clear rules',
    tryLine: 'Keep three to five rules and point to them often.',
    why: 'Clear rules and procedures go with fewer behavior problems.',
    source: 'Marzano et al., 2003',
    picture: 'Four smooth stones in a row',
  ),
  Idea(
    number: 7,
    category: IdeaCategory.calmClassroom,
    title: 'Rows for solo work',
    tryLine: 'Turn desks to rows when students work alone.',
    why: 'Students working alone stayed on task more in rows.',
    source: 'Wannarka & Ruhl, 2008',
    picture: 'Desks in neat rows from above',
  ),
  Idea(
    number: 8,
    category: IdeaCategory.calmClassroom,
    title: 'Two things at once',
    tryLine: 'Keep teaching while you walk toward the problem.',
    why: 'Good managers handled a problem without stopping the lesson.',
    source: 'Kounin, 1970',
    picture: 'Two kites held by one hand',
  ),
  Idea(
    number: 9,
    category: IdeaCategory.calmClassroom,
    title: 'Smooth changes',
    tryLine: 'Say the next step before anyone moves.',
    why:
        'More disruption happened during changes, unless they were structured.',
    source: 'Arlin, 1979',
    picture: 'Train switching tracks',
  ),
  Idea(
    number: 10,
    category: IdeaCategory.calmClassroom,
    title: 'More chances to answer',
    tryLine: 'Ask many short questions, not one long one.',
    why: 'More chances to respond brought more time on task.',
    source: 'Sutherland et al., 2003',
    picture: 'Many small bells on a line',
  ),
  Idea(
    number: 11,
    category: IdeaCategory.calmClassroom,
    title: 'Offer two choices',
    tryLine: 'Give two choices, and be happy with both.',
    why: 'Small choices share control and prevent power struggles.',
    source: 'Fay & Funk, 1995',
    picture: 'Path that splits toward two sunny hills',
  ),
  Idea(
    number: 12,
    category: IdeaCategory.calmClassroom,
    title: 'Empathy first',
    tryLine: 'Show you care before you give the consequence.',
    why: 'Empathy lets the student think about the mistake, not about you.',
    source: 'Fay & Funk, 1995',
    picture: 'Umbrella held over a small plant',
  ),
  Idea(
    number: 13,
    category: IdeaCategory.calmClassroom,
    title: 'Move around',
    tryLine: 'Walk through the room and stop near every desk.',
    why: 'Active supervision is one of 20 classroom practices that research supports.',
    source: 'Simonsen et al., 2008',
    picture: 'Dotted path winding between desks',
  ),
  Idea(
    number: 14,
    category: IdeaCategory.relationships,
    title: 'Relationships first',
    tryLine: 'Ask one quiet student about something they love.',
    why: 'Strong relationships went with about 31 percent fewer behavior problems.',
    source: 'Marzano & Marzano, 2003',
    picture: 'Two chairs facing each other by a window',
  ),
];

/// How many ideas the finished app must have.
const int expectedIdeaCount = 100;
