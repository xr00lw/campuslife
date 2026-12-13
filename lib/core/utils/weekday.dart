/// Converts [DateTime.weekday] (Mon=1 ... Sun=7) to the app's Persian
/// week index used in the database (Sat=1 ... Fri=7).
int persianWeekday(DateTime date) => ((date.weekday + 1) % 7) + 1;
