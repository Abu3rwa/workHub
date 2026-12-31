/// The eight groups the 100 teaching ideas belong to.
enum IdeaCategory {
  calmClassroom('Calm classroom'),
  relationships('Relationships'),
  memory('Memory'),
  checkingAndFeedback('Checking and feedback'),
  englishLearners('English learners'),
  readingAndWriting('Reading and writing'),
  historyAndThinking('History and thinking'),
  motivationAndGrowth('Motivation and growth');

  const IdeaCategory(this.label);

  /// The name shown to the teacher.
  final String label;
}
