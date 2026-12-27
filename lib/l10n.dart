enum Lang { ar, en }

extension LangX on Lang {
  bool get rtl => this == Lang.ar;
  String get code => this == Lang.ar ? 'ar' : 'en';
  String get label => this == Lang.ar ? 'العربية' : 'English';
}

/// كل نصوص الواجهة في مكان واحد: عربي أولًا وإنجليزي كامل.
class S {
  const S(this.lang);

  final Lang lang;

  String _t(String ar, String en) => lang == Lang.ar ? ar : en;

  String get appName => _t('مهام', 'Tasks');
  String get tagline => _t('يومك مرتب، خطوة بخطوة', 'Your day, one step at a time');

  String get today => _t('اليوم', 'Today');
  String get lists => _t('القوائم', 'Lists');
  String get stats => _t('الإحصائيات', 'Stats');

  String get goodMorning => _t('صباح الخير', 'Good morning');
  String get goodAfternoon => _t('مساء الخير', 'Good afternoon');
  String get goodEvening => _t('مساء الخير', 'Good evening');

  String get todayProgress => _t('إنجاز اليوم', "Today's progress");
  String doneOf(int done, int total) => _t('$done من $total مهمة', '$done of $total tasks');
  String get allDone => _t('خلصت كل مهام اليوم، برافو!', 'All done for today. Nice!');
  String get nothingYet => _t('ابدأ بمهمة صغيرة', 'Start with one small task');

  String get addTask => _t('مهمة جديدة', 'New task');
  String get editTask => _t('تعديل المهمة', 'Edit task');
  String get title => _t('عنوان المهمة', 'Task title');
  String get titleHint => _t('مثال: مراجعة محاضرة الداتا', 'e.g. Review the data lecture');
  String get note => _t('ملاحظة (اختياري)', 'Note (optional)');
  String get noteHint => _t('أي تفاصيل تساعدك بعدين', 'Anything that helps later');
  String get priority => _t('الأولوية', 'Priority');
  String get low => _t('منخفضة', 'Low');
  String get medium => _t('متوسطة', 'Medium');
  String get high => _t('عالية', 'High');
  String get dueDate => _t('الموعد', 'Due date');
  String get noDate => _t('بدون موعد', 'No date');
  String get customDate => _t('تاريخ آخر', 'Another date');
  String get tomorrow => _t('غدًا', 'Tomorrow');
  String get list => _t('القائمة', 'List');
  String get save => _t('حفظ', 'Save');
  String get cancel => _t('إلغاء', 'Cancel');
  String get delete => _t('حذف', 'Delete');
  String get deleteTaskTitle => _t('تحذف المهمة؟', 'Delete this task?');
  String get deleteTaskBody => _t('مش هينفع ترجعها بعد كده.', "You can't undo this.");
  String get titleRequired => _t('اكتب عنوان المهمة الأول', 'Give the task a title first');

  String get addList => _t('قائمة جديدة', 'New list');
  String get listName => _t('اسم القائمة', 'List name');
  String get listNameHint => _t('مثال: الكلية', 'e.g. College');
  String tasksCount(int n) => _t('$n مهمة', '$n tasks');
  String get emptyList => _t('مفيش مهام في القائمة دي', 'No tasks in this list yet');
  String get listsHint => _t('نظّم مهامك في قوائم', 'Group your tasks into lists');

  String get completedThisWeek => _t('أنجزت هذا الأسبوع', 'Completed this week');
  String get streak => _t('أيام متواصلة', 'Day streak');
  String dayStreak(int n) => _t('$n يوم', '$n days');
  String get byList => _t('التوزيع على القوائم', 'By list');
  String get lastSevenDays => _t('آخر ٧ أيام', 'Last 7 days');
  String get noStats => _t('لسه مفيش بيانات، خلّص مهمة وابدأ', 'No data yet. Finish a task to start');
  String get tasksDone => _t('مهام مكتملة', 'tasks done');

  String get overdue => _t('متأخرة', 'Overdue');
  String get todayLabel => _t('النهاردة', 'Today');
  String get language => _t('اللغة', 'Language');
  String get darkMode => _t('الوضع الليلي', 'Dark mode');
  String get settings => _t('الإعدادات', 'Settings');
  String get clearDone => _t('امسح المكتملة', 'Clear completed');
}
