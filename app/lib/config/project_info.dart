// Graduation project information shown on the About screen (Arabic / English).
class ProjectText {
  const ProjectText(this.en, this.ar);
  final String en;
  final String ar;
  String of(String lang) => lang == 'ar' ? ar : en;
}

class ProjectInfo {
  static const String appVersion = '1.0.0';

  /// Graduation project team members.
  static const List<ProjectText> team = [
    ProjectText('Diyari Jamal Qader', 'دياري جمال قادر'),
    ProjectText('Ako Kamal Saeed', 'اكو كمال سعيد'),
    ProjectText('Aland Hussien Jalal', 'ئەلەند حسين جلال'),
    ProjectText('Davyar Abdulkhaleq Rafiq', 'داڤيار عبدالخالق رفيق'),
  ];

  static const ProjectText supervisor = ProjectText('Dr. Dana Rasul', 'د. دانا رسول');
  static const ProjectText university = ProjectText('Al-Kitab University', 'جامعة الكتاب');
  static const ProjectText college = ProjectText('Engineering Technical College', 'الكلية التقنية الهندسية');
  static const ProjectText department = ProjectText(
    'Department of Cybersecurity and Cloud Computing',
    'قسم هندسة تقنيات الأمن السيبراني والحوسبة السحابية',
  );
  static const String year = '2026–2027';
}
